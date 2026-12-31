// Read-only queries on the electronics catalog.
const electronics = db.getSiblingDB("catalog").electronics;

print("First five documents:");
printjson(electronics.find().limit(5).toArray());

print("Laptops:");
printjson(electronics.countDocuments({ type: "laptop" }));

print("Smart phones with a 6-inch screen:");
printjson(electronics.countDocuments({ type: "smart phone", "screen size": 6 }));

print("Average smart phone screen size:");
printjson(
  electronics
    .aggregate([
      { $match: { type: "smart phone" } },
      { $group: { _id: "$type", average_screen_size: { $avg: "$screen size" } } },
    ])
    .toArray(),
);
