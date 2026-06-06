# Terraform

## Introduction
Dit deel van de repo documenteert het gedeelte "Terraform" in Project Hosting VCO3. 
De documentatie  bespreekt wat de [**code**](https://gitlab.com/it-factory-thomas-more/skil2.2/24-25/vco3/project-hosting-vco-3/-/tree/main/Step4-kubeadm/Terraform) doet en hoe het precies werkt.
Deze repo zet virtuele machines op in de Proxmox VE omgeving, die later kubernetes nodes zullen worden.




## Instructions.txt
Dit tekstbestand is een beknopte instructie-guide in het Engels die een systeembeheerder kan volgen om de applicatie werkende te krijgen.

## main.tf
Dit is het script. Hier gebeurt dé magie. 
Het script zet verschillende Ubuntu-VM's op in de Proxmox omgeving. Het is een typisch VM-provisioning script geschreven in de JSON-programmeertaal.


## cloud-init-config
Extra: dit is een geheugensteuntje dat je kan helpen om een cloud-init te maken. Alle stappen staan opgelijst zodat de systeembeheerder zeker geen stappen vergeet uit te voeren.