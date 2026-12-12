`Names: Sano Gervais`
`StudentId: 20251sen160`
`group: c`
`Project_name: Roadlink`
# Dataset Card – ROADLINK

- **Source:** Rwanda Transport Development Agency (RTDA) – [Road Network GIS Dataset](https://infrastructure.space.gov.rw/server/rest/services/Road_Network/FeatureServer/0)
- **Licence:** Not specified by the available dataset information. Permission and reuse terms should be confirmed with RTDA before redistribution.
- **Format:** JSON (ArcGIS FeatureSet).
- **Size:** 2,000 records; approximately 2.11 MB.
- **Date collected:** Not recorded.
- **What one record represents:** One road feature, containing a road reference number (`road_no`) and geographic coordinates (`geometry`).

**Privacy:** I checked the dataset and found no names, phone numbers, email addresses, or personal ID fields. No anonymisation was necessary.

**Limitation:** The source has `exceededTransferLimit: true`, so the 2,000 records may not represent the complete road network.

**Purpose:** I plan to use this dataset as the road-network reference for ROADLINK's road disruption reporting system.
