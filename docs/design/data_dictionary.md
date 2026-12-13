
# ROADLINK – Data Dictionary

## 1. Introduction

I designed the ROADLINK database to organize road-network information into seven related tables.

The data dictionary describes each table, its columns, primary keys, foreign keys, unique constraints and relationships.

The database is designed to reduce data duplication and make road information easier to manage.

## 2. Database Tables

The ROADLINK database contains the following tables:

1. DISTRICT
2. SETTLEMENT
3. ROAD_CLASS
4. ROAD_STATUS
5. ROAD_SOURCE
6. ROAD_TYPE
7. ROAD_SEGMENT

## 3. Table Definitions

### 3.1 DISTRICT

This table stores the names of districts where road segments are located.

| Column Name | Key | Description | Required | Unique |
|---|---|---|---|---|
| DISTRICT_ID | PK | Unique identifier for each district | Yes | Yes |
| DISTRICT_NAME | UQ | Name of the district | Yes | Yes |

**Constraints:**
- `PK_DISTRICT`: Primary key on `DISTRICT_ID`.
- `UQ_DISTRICT_NAME`: Unique constraint on `DISTRICT_NAME`.

### 3.2 SETTLEMENT

This table stores settlement information and connects each settlement to its district.

| Column Name | Key | Description | Required | Unique |
|---|---|---|---|---|
| SETTLEMENT_ID | PK | Unique identifier for each settlement | Yes | Yes |
| SETTLEMENT_NAME | UQ | Name of the settlement | Yes | No |
| DISTRICT_ID | FK | Identifies the district containing the settlement | Yes | No |

**Constraints:**
- `PK_SETTLEMENT`: Primary key on `SETTLEMENT_ID`.
- `UQ_SETTLEMENT_NAME_DISTRICT_ID`: Unique combination of `SETTLEMENT_NAME` and `DISTRICT_ID`.
- `FK_SETTLEMENT_DISTRICT`: References `DISTRICT(DISTRICT_ID)`.

### 3.3 ROAD_CLASS

This table stores different classifications of roads.

| Column Name | Key | Description | Required | Unique |
|---|---|---|---|---|
| CLASS_ID | PK | Unique identifier for each road class | Yes | Yes |
| CLASS_NAME | UQ | Name of the road classification | Yes | Yes |

**Constraints:**
- `PK_ROAD_CLASS`: Primary key on `CLASS_ID`.
- `UQ_ROAD_CLASS_NAME`: Unique constraint on `CLASS_NAME`.

### 3.4 ROAD_STATUS

This table stores the different statuses assigned to roads.

| Column Name | Key | Description | Required | Unique |
|---|---|---|---|---|
| STATUS_ID | PK | Unique identifier for each road status | Yes | Yes |
| STATUS_NAME | UQ | Name of the road status | Yes | Yes |

**Constraints:**
- `PK_ROAD_STATUS`: Primary key on `STATUS_ID`.
- `UQ_ROAD_STATUS_NAME`: Unique constraint on `STATUS_NAME`.

### 3.5 ROAD_SOURCE

This table stores information about the sources of road-network data.

| Column Name | Key | Description | Required | Unique |
|---|---|---|---|---|
| SOURCE_ID | PK | Unique identifier for each source | Yes | Yes |
| SOURCE_NAME | UQ | Name of the data source | Yes | Yes |

**Constraints:**
- `PK_ROAD_SOURCE`: Primary key on `SOURCE_ID`.
- `UQ_ROAD_SOURCE_NAME`: Unique constraint on `SOURCE_NAME`.

### 3.6 ROAD_TYPE

This table stores the different types of roads.

| Column Name | Key | Description | Required | Unique |
|---|---|---|---|---|
| TYPE_ID | PK | Unique identifier for each road type | Yes | Yes |
| TYPE_NAME | UQ | Name of the road type | Yes | Yes |

**Constraints:**
- `PK_ROAD_TYPE`: Primary key on `TYPE_ID`.
- `UQ_ROAD_TYPE_NAME`: Unique constraint on `TYPE_NAME`.

### 3.7 ROAD_SEGMENT

This is the main table of the ROADLINK database. It stores individual road segments and connects them to their settlement, classification, status, source and type.

| Column Name | Key | Description | Required | Unique |
|---|---|---|---|---|
| ROAD_SEGMENT_ID | PK | Unique identifier for each road segment | Yes | Yes |
| SOURCE_OBJECTID | UQ | Original identifier from the road-network dataset | Depends on source data | Yes |
| CLASS_ID | FK | Identifies the road classification | Yes | No |
| SETTLEMENT_ID | FK | Identifies the settlement containing the road | Yes | No |
| SOURCE_ID | FK | Identifies the source of the road information | Yes | No |
| STATUS_ID | FK | Identifies the road status | Yes | No |
| TYPE_ID | FK | Identifies the road type | Yes | No |

**Constraints:**
- `PK_ROAD_SEGMENT`: Primary key on `ROAD_SEGMENT_ID`.
- `UQ_ROAD_OBJECTID`: Unique constraint on `SOURCE_OBJECTID`.
- `FK_ROAD_CLASS`: References `ROAD_CLASS(CLASS_ID)`.
- `FK_ROAD_SETTLEMENT`: References `SETTLEMENT(SETTLEMENT_ID)`.
- `FK_ROAD_SOURCE`: References `ROAD_SOURCE(SOURCE_ID)`.
- `FK_ROAD_STATUS`: References `ROAD_STATUS(STATUS_ID)`.
- `FK_ROAD_TYPE`: References `ROAD_TYPE(TYPE_ID)`.

## 4. Database Relationships

I use primary keys and foreign keys to connect the tables.

| Parent Table | Child Table | Primary Key | Foreign Key | Relationship |
|---|---|---|---|---|
| DISTRICT | SETTLEMENT | DISTRICT_ID | DISTRICT_ID | One-to-Many |
| SETTLEMENT | ROAD_SEGMENT | SETTLEMENT_ID | SETTLEMENT_ID | One-to-Many |
| ROAD_CLASS | ROAD_SEGMENT | CLASS_ID | CLASS_ID | One-to-Many |
| ROAD_STATUS | ROAD_SEGMENT | STATUS_ID | STATUS_ID | One-to-Many |
| ROAD_SOURCE | ROAD_SEGMENT | SOURCE_ID | SOURCE_ID | One-to-Many |
| ROAD_TYPE | ROAD_SEGMENT | TYPE_ID | TYPE_ID | One-to-Many |

### Relationship Explanation

- One district can have many settlements.
- One settlement can contain many road segments.
- One road class can be assigned to many road segments.
- One road status can be assigned to many road segments.
- One road source can provide information about many road segments.
- One road type can describe many road segments.

Each road segment references the appropriate records using foreign keys.

## 5. Key Abbreviations

| Abbreviation | Meaning |
|---|---|
| PK | Primary Key |
| FK | Foreign Key |
| UQ | Unique Constraint |
| 1:M | One-to-Many Relationship |

## 6. Conclusion

I designed the ROADLINK database using seven related tables. Each table has a specific responsibility, while primary keys and foreign keys maintain relationships between the records.

This structure reduces unnecessary duplication and helps maintain data consistency. It will also provide a foundation for implementing the ROADLINK system using Oracle Database and PL/SQL.
