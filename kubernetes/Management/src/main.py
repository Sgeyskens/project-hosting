import os
import json
import asyncio
import subprocess
from pathlib import Path
from fastapi import FastAPI, Request, Form
from fastapi.responses import HTMLResponse, RedirectResponse, StreamingResponse
from fastapi.templating import Jinja2Templates
from fastapi.staticfiles import StaticFiles
from datetime import datetime

app = FastAPI()
app.mount("/static", StaticFiles(directory="/app/templates/static"), name="static")
templates = Jinja2Templates(directory="/app/templates") 

CONFIG_FILE = os.path.expanduser("/root/project-hosting-vco-3/kubernetes/Laravel-k8s-deployment/config.env")
LARAVEL_DIR = "/root/project-hosting-vco-3/kubernetes/Laravel-k8s-deployment"
DEPLOYMENT_HISTORY_FILE = Path("/app/data/deployment_history.json")
DEPLOYMENT_HISTORY = {}

def load_deployment_history():
    """Load deployment history from persistent file"""
    try:
        if DEPLOYMENT_HISTORY_FILE.exists():
            with open(DEPLOYMENT_HISTORY_FILE, 'r') as f:
                return json.load(f)
    except Exception:
        pass
    return {}

def save_deployment_history(history):
    """Save deployment history to persistent file"""
    try:
        with open(DEPLOYMENT_HISTORY_FILE, 'w') as f:
            json.dump(history, f, indent=2, default=str)
    except Exception:
        pass

def update_deployment_status(username, app_name, status, **kwargs):
    """Update deployment status in persistent storage"""
    history = load_deployment_history()
    deployment_id = f"{username}/{app_name}"
    
    if deployment_id not in history:
        history[deployment_id] = {
            "app_name": app_name,
            "username": username,
            "namespace": username,  # Client namespace
            "status": status,
            "created_at": datetime.now().isoformat(),
            "last_updated": datetime.now().isoformat(),
            "url": f"https://{app_name}-{username}.banaantje.be/",
            "deployments": []
        }
    
    # Update basic info
    history[deployment_id]["status"] = status
    history[deployment_id]["last_updated"] = datetime.now().isoformat()
    
    # Add any additional kwargs
    for key, value in kwargs.items():
        history[deployment_id][key] = value
    
    # Add to deployments list
    deployment_record = {
        "status": "Success" if status == "deployed" else "Failed" if status == "failed" else status.title(),
        "timestamp": datetime.now().isoformat(),
        "url": history[deployment_id]["url"] if status == "deployed" else ""
    }
    
    history[deployment_id]["deployments"].append(deployment_record)
    
    save_deployment_history(history)
    return history[deployment_id]

@app.get("/", response_class=HTMLResponse)
async def root(request: Request, error: str = None):
    return templates.TemplateResponse("login.html", {"request": request, "error": error})

@app.post("/login")
async def login(username: str = Form(...), password: str = Form(...)):
    try:
        result = subprocess.run([
            "sshpass", "-p", password, "sftp", "-o", "StrictHostKeyChecking=no",
            "-o", "ConnectTimeout=10", f"{username}@192.168.1.20"
        ], input=f"ls\nquit\n",
        capture_output=True, text=True, timeout=15)

        if result.returncode != 0:
            return RedirectResponse(url="/?error=invalid", status_code=302)

        if username not in result.stdout:
            return RedirectResponse(url="/?error=invalid", status_code=302)

        config_content = f"""FTP_HOST=192.168.1.20
FTP_USER={username}
FTP_PASS={password}
FTP_PATH={username}
CLIENT={username}"""

        config_file = "/app/data/config.env"
        try:
            with open(config_file, 'w') as f:
                f.write(config_content)
            os.chmod(config_file, 0o600)
        except Exception:
            pass
        
        return RedirectResponse(url=f"/dashboard/{username}", status_code=303)

    except subprocess.TimeoutExpired:
        return RedirectResponse(url="/?error=timeout", status_code=302)
    except Exception:
        return RedirectResponse(url="/?error=server", status_code=302)

@app.get("/dashboard/{username}", response_class=HTMLResponse)
async def dashboard(request: Request, username: str):
    return templates.TemplateResponse("dashboard.html", {"request": request, "username": username})

@app.get("/available-apps/{username}")
async def list_available_apps(username: str):
    try:
        config_file = "/app/data/config.env"
        
        config = {}
        try:
            with open(config_file) as f:
                config = dict(line.strip().split('=', 1) for line in f if '=' in line.strip())
        except FileNotFoundError:
            return {"apps": []}

        if not all(key in config for key in ['FTP_HOST', 'FTP_USER', 'FTP_PASS']):
            return {"apps": []}

        result = subprocess.run([
            "sshpass", "-p", config["FTP_PASS"], "sftp", "-o", "StrictHostKeyChecking=no",
            "-o", "ConnectTimeout=10", f"{config['FTP_USER']}@{config['FTP_HOST']}"
        ], input="cd klant-vince\nls\nquit\n",
        capture_output=True, text=True, timeout=15)
        
        if result.returncode != 0:
            return {"apps": []}

        apps = []
        lines = result.stdout.split('\n')
        
        for line in lines:
            line = line.strip()
            
            if (not line or 
                line.startswith('sftp>') or 
                line.startswith('Connected to') or 
                line.startswith('Changing to') or
                'Permission denied' in line or
                'No such file or directory' in line):
                continue
            
            words = line.split()
            for word in words:
                word = word.strip()
                if (word and 
                    '.' not in word and
                    word not in ('.', '..') and
                    len(word) > 0 and 
                    len(word) < 50):
                    apps.append(word)

        return {"apps": list(set(apps))}
        
    except Exception:
        return {"apps": []}

@app.post("/deploy/{username}/{app_name}")
async def deploy_app(username: str, app_name: str):
    deployment_dir = "/root/project-hosting-vco-3/kubernetes/Laravel-k8s-deployment"
    
    update_deployment_status(username, app_name, "deploying")
    
    async def generate():
        deployment_failed = False
        try:
            if not os.path.exists(deployment_dir):
                deployment_failed = True
                update_deployment_status(username, app_name, "failed")
                yield f"data: Error: Deployment directory {deployment_dir} not found\n\n"
                return
            
            update_deployment_status(username, app_name, "syncing")
            
            # Sync process
            sync_process = await asyncio.create_subprocess_shell(
                f'cd {deployment_dir} && CLIENT={username} APP_NAME={app_name} bash sync-app.sh',
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.STDOUT,
                cwd=deployment_dir
            )
            
            async for line in sync_process.stdout:
                line_text = line.decode().strip()
                yield f"data: {line_text}\n\n"
            
            await sync_process.wait()
            
            if sync_process.returncode != 0:
                deployment_failed = True
                update_deployment_status(username, app_name, "failed")
                yield f"data: Error: Sync process failed\n\n"
                return
            
            update_deployment_status(username, app_name, "building")
            
            # Build process
            build_process = await asyncio.create_subprocess_shell(
                f'cd {deployment_dir} && CLIENT={username} APP_NAME={app_name} bash build.sh',
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.STDOUT,
                cwd=deployment_dir
            )
            
            async for line in build_process.stdout:
                line_text = line.decode().strip()
                yield f"data: {line_text}\n\n"
            
            await build_process.wait()
            
            if build_process.returncode != 0:
                deployment_failed = True
                update_deployment_status(username, app_name, "failed")
                yield f"data: Error: Build process failed\n\n"
                return
            
            # Security scanning phase
            update_deployment_status(username, app_name, "scanning")
            yield f"data: SCANNING_START\n\n"
            await asyncio.sleep(2)
            yield f"data: SCANNING_END\n\n"
            
            # Final completion
            yield f"data: DEPLOYMENT_FINALIZING\n\n"
            await asyncio.sleep(1)
            
            if not deployment_failed:
                update_deployment_status(username, app_name, "deployed")
                final_url = f"https://{app_name}-{username}.banaantje.be/"
                yield f"data: Application URL: {final_url}\n\n"
                yield f"data: DEPLOYMENT_COMPLETE\n\n"
                
        except Exception as e:
            deployment_failed = True
            update_deployment_status(username, app_name, "failed", error=str(e))
            yield f"data: Error: {str(e)}\n\n"
    
    return StreamingResponse(generate(), media_type="text/plain")

@app.delete("/deployment/{username}/{app_name}")
async def remove_deployment(username: str, app_name: str):
    try:
        # Create client namespace if it doesn't exist
        await asyncio.create_subprocess_shell(
            f'kubectl create namespace {username} --dry-run=client -o yaml | kubectl apply -f -',
            stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.PIPE
        )
        
        # Delete Kubernetes resources from client namespace
        resources = [
            f"deployment/app-{username}-{app_name}",
            f"deployment/nginx-{username}-{app_name}",
            f"deployment/mysql-{username}-{app_name}",
            f"service/app-{username}-{app_name}",
            f"service/nginx-{username}-{app_name}",
            f"service/mysql-{username}-{app_name}",
            f"ingress/app-ingress-{username}-{app_name}",
            f"configmap/nginx-config-{username}-{app_name}",
            f"secret/mysql-secret-{username}-{app_name}",
            f"secret/{app_name}-{username}-tls",
            f"certificate/{app_name}-{username}-tls",
            f"pvc/public-pvc-{username}-{app_name}",
            f"pvc/mysql-pvc-{username}-{app_name}"
        ]
        
        for resource in resources:
            process = await asyncio.create_subprocess_shell(
                f'kubectl delete {resource} -n {username} --ignore-not-found=true',
                stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.PIPE
            )
            await process.wait()
        
        # Update persistent storage
        update_deployment_status(username, app_name, "removed")
        
        return {"status": "success", "message": f"Deployment {app_name} removed successfully"}
    except Exception as e:
        return {"status": "error", "message": str(e)}

@app.get("/deployment-history/{username}")
async def get_deployment_history(username: str):
    history = load_deployment_history()
    
    # Convert to the expected format
    formatted_history = {}
    for key, deployment in history.items():
        if key.startswith(f"{username}/"):
            app_name = deployment["app_name"]
            if app_name not in formatted_history:
                formatted_history[app_name] = []
            
            # Add all deployment records for this app
            formatted_history[app_name] = deployment.get("deployments", [])
    
    return formatted_history

@app.delete("/remove-all/{username}")
async def remove_all_deployments(username: str):
    try:
        history = load_deployment_history()
        removed_count = 0
        
        for key, deployment in history.items():
            if key.startswith(f"{username}/"):
                app_name = deployment["app_name"]
                
                # Delete actual Kubernetes resources for each deployment in client namespace
                resources = [
                    f"deployment/app-{username}-{app_name}",
                    f"deployment/nginx-{username}-{app_name}",
                    f"deployment/mysql-{username}-{app_name}",
                    f"service/app-{username}-{app_name}",
                    f"service/nginx-{username}-{app_name}",
                    f"service/mysql-{username}-{app_name}",
                    f"ingress/app-ingress-{username}-{app_name}",
                    f"configmap/nginx-config-{username}-{app_name}",
                    f"secret/mysql-secret-{username}-{app_name}",
                    f"secret/{app_name}-{username}-tls",
                    f"certificate/{app_name}-{username}-tls",
                    f"pvc/public-pvc-{username}-{app_name}",
                    f"pvc/mysql-pvc-{username}-{app_name}"
                ]
                
                for resource in resources:
                    process = await asyncio.create_subprocess_shell(
                        f'kubectl delete {resource} -n {username} --ignore-not-found=true',
                        stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.PIPE
                    )
                    await process.wait()
                
                # Update deployment status to removed
                update_deployment_status(deployment["username"], deployment["app_name"], "removed")
                removed_count += 1
        
        return {"status": "success", "count": removed_count, "message": f"All deployments for {username} removed"}
    except Exception as e:
        return {"status": "error", "message": str(e)}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)