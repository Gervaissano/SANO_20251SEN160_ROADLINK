# ROADLINK – Data Normalization

## 1. Introduction

I will use the Rwanda Road Network dataset provided by the Rwanda Transport Development Agency (RTDA) to design the ROADLINK database.

The dataset contains information about roads, including road numbers, settlements, districts, road classes, statuses, sources, types and road lengths.

**Dataset source:** https://infrastructure.space.gov.rw/server/rest/services/Road_Network/FeatureServer/0

The main purpose of normalization is to organize the data into related tables, reduce duplication and make database management easier.

## 2. Unnormalized Form (UNF)

Initially, road information can be stored in one large table. This means that road details and descriptive information are stored together.

Example:

| Object ID | Road No | Settlement | District | Class | Status | Source | Type | Length |
|---|---|---|---|---|---|---|---|---|
| 101 | RN01 | Nyamirambo | Nyarugenge | National | Active | RTDA | Main Road | 5.2 |
| 102 | RN02 | Kimisagara | Nyarugenge | District | Active | RTDA | Secondary Road | 3.5 |
| 103 | RN03 | Remera | Gasabo | District | Under Review | RTDA | Main Road | 4.8 |

**Problem:** Information such as district names, road classes and statuses may be repeated in many records.

## 3. First Normal Form (1NF)

To achieve 1NF, I ensure that:

- Each column contains only one value.
- Each row represents one road segment.
- Every record has a unique identifier.
- Repeating groups are removed.

Example:

| Road Segment ID | Object ID | Road No | Settlement | District | Class | Status | Length |
|---|---|---|---|---|---|---|---|
| 1 | 101 | RN01 | Nyamirambo | Nyarugenge | National | Active | 5.2 |
| 2 | 102 | RN02 | Kimisagara | Nyarugenge | District | Active | 3.5 |
| 3 | 103 | RN03 | Remera | Gasabo | District | Under Review | 4.8 |

**Dependency removed:** I remove repeating groups by ensuring that every row represents one road segment and each column contains a single value.

## 4. Second Normal Form (2NF)

To achieve 2NF, the table must already satisfy 1NF, and every non-key attribute must depend on the whole primary key.

I separate repeated descriptive information into different tables to reduce duplication.

The tables are:

- DISTRICT
- SETTLEMENT
- ROAD_CLASS
- ROAD_STATUS
- ROAD_SOURCE
- ROAD_TYPE
- ROAD_SEGMENT

The ROAD_SEGMENT table will use foreign keys to connect to the other tables.

**Dependency removed:** I separate descriptive information into its own tables to avoid repeating the same names and descriptions in every road record. The proposed ROAD_SEGMENT table has a single-column primary key, so it has no partial-key dependency.

## 5. Third Normal Form (3NF)

To achieve 3NF, the database must already satisfy 2NF, and non-key attributes must depend only on the primary key.

For example, a settlement belongs to a district. Therefore, I store the district information in the DISTRICT table and connect it to SETTLEMENT using a foreign key.

The final tables are:

### DISTRICT

| DISTRICT_ID (PK) | DISTRICT_NAME |
|---|---|
| 1 | Nyarugenge |
| 2 | Gasabo |

### SETTLEMENT

| SETTLEMENT_ID (PK) | SETTLEMENT_NAME | DISTRICT_ID (FK) |
|---|---|---|
| 1 | Nyamirambo | 1 |
| 2 | Kimisagara | 1 |
| 3 | Remera | 2 |

### ROAD_CLASS

| CLASS_ID (PK) | CLASS_NAME |
|---|---|
| 1 | National |
| 2 | District |

### ROAD_STATUS

| STATUS_ID (PK) | STATUS_NAME |
|---|---|
| 1 | Active |
| 2 | Under Review |

### ROAD_SOURCE

| SOURCE_ID (PK) | SOURCE_NAME |
|---|---|
| 1 | RTDA |

### ROAD_TYPE

| TYPE_ID (PK) | TYPE_NAME |
|---|---|
| 1 | Main Road |
| 2 | Secondary Road |

### ROAD_SEGMENT

| ROAD_SEGMENT_ID (PK) | SOURCE_OBJECTID | ROAD_NO | SETTLEMENT_ID (FK) | CLASS_ID (FK) | STATUS_ID (FK) | SOURCE_ID (FK) | TYPE_ID (FK) | LENGTH_KM |
|---|---|---|---|---|---|---|---|---|
| 1 | 101 | RN01 | 1 | 1 | 1 | 1 | 1 | 5.2 |
| 2 | 102 | RN02 | 2 | 2 | 1 | 1 | 2 | 3.5 |
| 3 | 103 | RN03 | 3 | 2 | 2 | 1 | 1 | 4.8 |

**Dependency removed:** I remove transitive dependencies by storing district, settlement, class, status, source and type information in separate tables.

## 6. Final Database Relationships

I will use the following relationships in the ROADLINK database:

| Parent Table | Child Table | Relationship |
|---|---|---|
| DISTRICT | SETTLEMENT | One-to-Many (1:M) |
| SETTLEMENT | ROAD_SEGMENT | One-to-Many (1:M) |
| ROAD_CLASS | ROAD_SEGMENT | One-to-Many (1:M) |
| ROAD_STATUS | ROAD_SEGMENT | One-to-Many (1:M) |
| ROAD_SOURCE | ROAD_SEGMENT | One-to-Many (1:M) |
| ROAD_TYPE | ROAD_SEGMENT | One-to-Many (1:M) |

Each road segment references its settlement, class, status, source and type through foreign keys.

I will not add DISTRICT_ID directly to ROAD_SEGMENT because the district can already be identified through SETTLEMENT.

## 7. Raw Data Mapping

I will organize the original dataset fields as follows:

| Raw Field | Target Table | Target Column |
|---|---|---|
| objectid | ROAD_SEGMENT | SOURCE_OBJECTID |
| road_no | ROAD_SEGMENT | ROAD_NO |
| settlement | SETTLEMENT | SETTLEMENT_NAME |
| district | DISTRICT | DISTRICT_NAME |
| class | ROAD_CLASS | CLASS_NAME |
| status | ROAD_STATUS | STATUS_NAME |
| source | ROAD_SOURCE | SOURCE_NAME |
| type | ROAD_TYPE | TYPE_NAME |
| length_km | ROAD_SEGMENT | LENGTH_KM |
| created_date | ROAD_SEGMENT | CREATED_DATE |

During implementation, I will convert road lengths into numeric values and date fields into the correct date format. I will also check for missing values, duplicate records and inconsistent names.

## 8. Conclusion

I have designed the ROADLINK database using seven related tables. The normalization process moves from UNF to 1NF, 2NF and finally 3NF.

The final design reduces repeated information and connects the tables using primary and foreign keys. This structure will make it easier to manage road information and support the planned ROADLINK system.

The design will be implemented in Oracle Database during the next project phase.
