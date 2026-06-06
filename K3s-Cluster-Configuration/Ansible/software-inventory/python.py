import subprocess

# Define files
file_vm0 = "files/192.168.1.10.txt"
file_vm1 = "files/192.168.1.11.txt"
file_vm2 = "files/192.168.1.12.txt"
approved_file = "files/approved_packages.txt"

# Read approved package list and remove extra spaces
with open(approved_file, "r") as f:
    approved_packages = set(line.strip() for line in f)

def check_packages(vm_name, vm_file):
    print(f"Checking {vm_name}:")
    found_any = False
    
    # Read installed packages
    with open(vm_file, "r") as f:
        installed_packages = [line.strip() for line in f]

    # Find unapproved packages
    unapproved = [pkg for pkg in installed_packages if pkg not in approved_packages]

    if unapproved:
        for pkg in unapproved:
            print(pkg)
        found_any = True
    else:
        print("All packages are approved!")

# Run checks
check_packages("ubuntu-vm-0", file_vm0)
check_packages("ubuntu-vm-1", file_vm1)
check_packages("ubuntu-vm-2", file_vm2)
