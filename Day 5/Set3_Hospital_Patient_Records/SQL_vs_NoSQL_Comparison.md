# SQL and NoSQL – Short Comparison

| Point | SQL database | NoSQL database |
|---|---|---|
| Structure | Data is usually stored in related tables with rows and columns. | Data may be stored as documents, key-value pairs, graphs or other structures. |
| Consistency | Commonly supports strong transaction rules and relationships using keys. | Consistency depends on the NoSQL database; some systems offer strong consistency and some offer eventual consistency. |
| Scalability | Often scaled by increasing server capacity; some systems also support distributed scaling. | Many NoSQL systems are designed to scale across multiple servers. |
| Typical use | Banking, hospital billing and systems needing structured relationships. | Flexible application data, large distributed applications and data with changing structures. |

## Example for hospital records
SQL is a suitable choice when patient, doctor, visit and billing records must be linked using primary keys, foreign keys and transactions. A NoSQL database may be useful when an application stores flexible documents, but the data model and consistency needs should be considered.
