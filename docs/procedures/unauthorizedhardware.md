# CIS1.2: Address Unauthorized Assets
## 1. Identificatie
### Wat zijn ongeautoriseerde assets (hardware)?
Unauthorized assets zijn assets die niet voorkomen op onze authorizatie-inventarisatie lijst. De lijst is als het ware een "whitelist" met alle toegelaten hardware assets. De lijst is te vinden op het volgende adres: [`docs/inventory/Hardware Inventory`](https://gitlab.com/it-factory-thomas-more/skil2.2/24-25/vco3/project-hosting-vco-3/-/blob/main/docs/inventory/Hardware-inventory.md) en [`docs/inventory/Network-inventory.md`](https://gitlab.com/it-factory-thomas-more/skil2.2/24-25/vco3/project-hosting-vco-3/-/blob/main/docs/inventory/Network-inventory.md).
### Hoe worden ongeautoriseerde assets geidentificeerd?
Dit kan op verschillende manieren worden geidentificeerd. De meest voor de hand liggende is door netwerk-scans op route basis. 
Alle niet-herkende apparaten worden geflagged met behulp van het [`unauthorized-assest.sh`](https://gitlab.com/it-factory-thomas-more/skil2.2/24-25/vco3/project-hosting-vco-3/-/blob/main/Step4-kubeadm/scripts/unauthorized-assest.sh) bash-script. 
Andere voorbeelden van identificatiemethoden zijn bijvoorbeeld fysieke surveys of anonieme tips van gebruikers.



## 2. Meldingsplicht
Wanneer wordt ontdekt dat ongeautoriseerde apparaten zich in het systeem bevinden, dan moeten deze worden gemeld bij de aangestelde DPO.

## 3. Onderzoek en actie
De aangestelde DPO zal een onderzoek lanceren. Indien het onderzoeksteam tot de vaststelling komt dat het wel degelijk een ongeautoriseerd apparaat is, zou het weleens kwaardaardig kunnen zijn. Het apparaat dient daarom zo snel mogelijk te worden van het systeem om verdere schade te vermijden.
Het onderzoeksteam onderzoekt alsook hoe het apparaat in het systeem is kunnen geraken en of het schade heeft berokkend. Dit onderzoek dient zeer breed uit gevoerd te worden, elke mogelijke piste dient te worden onderzocht. Inclusief dataverlies, datalekken, fouten in het systeem, enz.

## 4. Rapport
Aan het einde van het onderzoek dient het onderzoeksteam alsook de DPO een rapport te schrijven waarin staat wat er is aangepast zodat dit niet meer kan gebeuren in de toekomst.
Het rapport wordt intern, met alle IT-gerelateerde team-leads gedeeld.