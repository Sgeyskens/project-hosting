# **Beveiligingsbeleid: Uitschakelen van inactieve gebruikersaccounts**

## 1. Doel
Het doel van dit beleid is om de veiligheid van onze IT-systemen te waarborgen door gebruikersaccounts die gedurende een bepaalde periode niet zijn gebruikt, automatisch of handmatig uit te schakelen. Dit voorkomt dat vergeten of verouderde accounts misbruikt kunnen worden door onbevoegde personen.

## 2. Toepassingsgebied
Dit beleid is van toepassing op alle gebruikersaccounts binnen:
- Servers (Linux, Proxmox, Kubernetes)
- Netwerkapparatuur (pfSense)
- Opslagsystemen (TrueNAS)
- Andere beheerde IT-assets binnen het project of organisatie

## 3. Beleid

### 3.1 Inactieve periode
Een gebruikersaccount wordt als **inactief** beschouwd wanneer:
- De gebruiker gedurende **30 aaneengesloten dagen** geen enkele aanmelding heeft verricht;
- Of geen enkele activiteit (zoals bestandsoverdracht, commando-uitvoering of dashboardbezoek) heeft plaatsgevonden.

### 3.2 Acties bij inactiviteit

| Inactieve periode | Actie                  | Verantwoordelijke        |
|-------------------|------------------------|---------------------------|
| 30 dagen          | Waarschuwing per e-mail | Systeembeheerder / Admin |
| 45 dagen          | Account tijdelijk uitschakelen (lock) | Systeembeheerder         |
| 90 dagen          | Account permanent uitschakelen of verwijderen | Systeembeheerder (in overleg met verantwoordelijke) |

### 3.3 Beveiligingsmaatregelen
- Uitgeschakelde accounts blijven behouden in het systeem voor auditingdoeleinden tenzij anders beslist.
- Accounts van voormalige medewerkers worden onmiddellijk uitgeschakeld na uitdiensttreding.
- De heractivering van een account kan enkel na goedkeuring van de verantwoordelijke en herauthenticatie van de gebruiker.

## 4. Uitzonderingen
- **Serviceaccounts** en **geautomatiseerde accounts** (zoals `terraform@pve`) worden geëvalueerd op basis van logs, niet alleen loginactiviteit.
- Tijdelijke projectaccounts kunnen worden uitgezonderd, mits er een einddatum wordt vastgelegd bij creatie.

## 5. Verantwoordelijkheden
- De **IT-beheerder** is verantwoordelijk voor het uitvoeren van maandelijkse controles op inactieve accounts.
- Elke gebruiker is verantwoordelijk voor het actief houden van zijn/haar account bij relevante betrokkenheid.

## 6. Logging en documentatie
Alle acties (waarschuwingen, uitschakelingen, verwijderingen) worden gedocumenteerd in het centrale gebruikersregister, inclusief:
- Gebruikersnaam
- Laatste activiteit
- Uitvoeringsdatum en verantwoordelijke

## 7. Handhaving
Niet-naleving van dit beleid kan leiden tot het blokkeren van toegang en verdere interne maatregelen. Regelmatige audits zullen uitgevoerd worden om de naleving te verzekeren.

