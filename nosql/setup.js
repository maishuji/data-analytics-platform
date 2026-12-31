// List databases and collections, then index electronics by type.
print("Databases:");
printjson(db.adminCommand({ listDatabases: 1, nameOnly: true }).databases.map((d) => d.name));

print("Collections in catalog:");
printjson(db.getSiblingDB("catalog").getCollectionNames());

const electronics = db.getSiblingDB("catalog").electronics;
print("Index created:");
printjson(electronics.createIndex({ type: 1 }));
print("Indexes on electronics:");
printjson(electronics.getIndexes());
