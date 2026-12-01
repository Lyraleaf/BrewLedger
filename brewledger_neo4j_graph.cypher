// ============================================================================
// BrewLedger Neo4j Knowledge Graph Definition & Cypher Queries
// Project: BrewLedger - Part 4: TO BE Data Architecture
// Team: Team Ikigai | PUP Open University System (MSIT - October 2026)
// Nodes: Product, Ingredient, Supplier, Branch, Recipe
// Relationships: USES, SUPPLIED_BY, AVAILABLE_AT, SUBSTITUTE_FOR, PART_OF_RECIPE
// ============================================================================

// 1. Clear existing graph
MATCH (n) DETACH DELETE n;

// 2. Create Constraints
CREATE CONSTRAINT IF NOT EXISTS FOR (p:Product) REQUIRE p.id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (i:Ingredient) REQUIRE i.id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (s:Supplier) REQUIRE s.id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (b:Branch) REQUIRE b.id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (r:Recipe) REQUIRE r.id IS UNIQUE;

// 3. Create Branches
CREATE (b1:Branch {id: 1, name: 'Makati Flagship', city: 'Makati'})
CREATE (b2:Branch {id: 2, name: 'BGC High Street', city: 'Taguig'})
CREATE (b3:Branch {id: 3, name: 'PUP Manila Campus', city: 'Manila'})
CREATE (b4:Branch {id: 4, name: 'Quezon City Hub', city: 'Quezon City'});

// 4. Create Suppliers
CREATE (s1:Supplier {id: 1, name: 'Benguet Highland Roasters', lead_time_days: 3, region: 'Cordillera'})
CREATE (s2:Supplier {id: 2, name: 'Batangas Barako Coffee Traders', lead_time_days: 2, region: 'Southern Tagalog'})
CREATE (s3:Supplier {id: 3, name: 'Laguna Farm Dairy Co.', lead_time_days: 1, region: 'Laguna'})
CREATE (s4:Supplier {id: 4, name: 'Oat-Pure Beverage Phils', lead_time_days: 2, region: 'Metro Manila'})
CREATE (s5:Supplier {id: 5, name: 'Monin & Sweet Flavors', lead_time_days: 4, region: 'Metro Manila'});

// 5. Create Ingredients
CREATE (i1:Ingredient {id: 1, name: 'Arabica Espresso Beans', unit: 'g', reorder_level: 1000})
CREATE (i2:Ingredient {id: 2, name: 'Liberica Barako Beans', unit: 'g', reorder_level: 800})
CREATE (i3:Ingredient {id: 3, name: 'Whole Fresh Dairy Milk', unit: 'ml', reorder_level: 3000})
CREATE (i4:Ingredient {id: 4, name: 'Barista Oat Milk', unit: 'ml', reorder_level: 2500})
CREATE (i5:Ingredient {id: 5, name: 'Vanilla Syrup', unit: 'ml', reorder_level: 500})
CREATE (i6:Ingredient {id: 6, name: 'Salted Caramel Sauce', unit: 'ml', reorder_level: 500})
CREATE (i7:Ingredient {id: 7, name: 'Ceremonial Matcha Powder', unit: 'g', reorder_level: 400})
CREATE (i8:Ingredient {id: 8, name: 'Butter Croissant Dough', unit: 'pcs', reorder_level: 20});

// 6. Create Products (Menu Items)
CREATE (p1:Product {id: 1, name: 'Highland Espresso Double', price: 120.00, category: 'Espresso'})
CREATE (p2:Product {id: 2, name: 'Spanish Latte', price: 165.00, category: 'Espresso'})
CREATE (p3:Product {id: 3, name: 'Barista Oat Cappuccino', price: 185.00, category: 'Espresso'})
CREATE (p4:Product {id: 4, name: 'Batangas Barako Cold Brew', price: 140.00, category: 'Cold Brew'})
CREATE (p5:Product {id: 5, name: 'Salted Caramel Oat Macchiato', price: 195.00, category: 'Cold Brew'});

// 7. Create Recipes
CREATE (r1:Recipe {id: 101, name: 'Recipe: Highland Espresso'})
CREATE (r2:Recipe {id: 102, name: 'Recipe: Spanish Latte'})
CREATE (r3:Recipe {id: 103, name: 'Recipe: Oat Cappuccino'})
CREATE (r4:Recipe {id: 104, name: 'Recipe: Barako Cold Brew'})
CREATE (r5:Recipe {id: 105, name: 'Recipe: Salted Caramel Macchiato'});

// 8. Connect Products to Recipes (PART_OF_RECIPE / HAS_RECIPE)
CREATE (p1)-[:HAS_RECIPE]->(r1)
CREATE (p2)-[:HAS_RECIPE]->(r2)
CREATE (p3)-[:HAS_RECIPE]->(r3)
CREATE (p4)-[:HAS_RECIPE]->(r4)
CREATE (p5)-[:HAS_RECIPE]->(r5);

// 9. Connect Recipes to Ingredients (USES, with qty)
CREATE (r1)-[:USES {qty: 18, unit: 'g'}]->(i1)

CREATE (r2)-[:USES {qty: 18, unit: 'g'}]->(i1)
CREATE (r2)-[:USES {qty: 200, unit: 'ml'}]->(i3)
CREATE (r2)-[:USES {qty: 20, unit: 'ml'}]->(i5)

CREATE (r3)-[:USES {qty: 18, unit: 'g'}]->(i1)
CREATE (r3)-[:USES {qty: 180, unit: 'ml'}]->(i4)

CREATE (r4)-[:USES {qty: 25, unit: 'g'}]->(i2)

CREATE (r5)-[:USES {qty: 18, unit: 'g'}]->(i1)
CREATE (r5)-[:USES {qty: 180, unit: 'ml'}]->(i4)
CREATE (r5)-[:USES {qty: 25, unit: 'ml'}]->(i6);

// 10. Connect Ingredients to Suppliers (SUPPLIED_BY)
CREATE (i1)-[:SUPPLIED_BY {contract: 'Exclusive Highland Grade', cost_unit: 1.20}]->(s1)
CREATE (i2)-[:SUPPLIED_BY {contract: 'Lipa Heritage Single Estate', cost_unit: 0.90}]->(s2)
CREATE (i3)-[:SUPPLIED_BY {contract: 'Cold-chain daily dispatch', cost_unit: 0.12}]->(s3)
CREATE (i4)-[:SUPPLIED_BY {contract: 'Plant-base Barista Tier', cost_unit: 0.22}]->(s4)
CREATE (i5)-[:SUPPLIED_BY {contract: 'Artisan syrup partner', cost_unit: 0.45}]->(s5)
CREATE (i6)-[:SUPPLIED_BY {contract: 'Artisan syrup partner', cost_unit: 0.50}]->(s5)
CREATE (i7)-[:SUPPLIED_BY {contract: 'Uji Direct Import', cost_unit: 2.50}]->(s5)
CREATE (i8)-[:SUPPLIED_BY {contract: 'French butter pastry', cost_unit: 35.00}]->(s3);

// 11. Connect Products to Branches (AVAILABLE_AT)
CREATE (p1)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b1)
CREATE (p1)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b2)
CREATE (p1)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b3)
CREATE (p1)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b4)

CREATE (p2)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b1)
CREATE (p2)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b2)
CREATE (p2)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b3)

CREATE (p3)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b1)
CREATE (p3)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b2)

CREATE (p4)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b1)
CREATE (p4)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b3)

CREATE (p5)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b1)
CREATE (p5)-[:AVAILABLE_AT {stock_status: 'In Stock'}]->(b2);

// 12. Create Substitutions (SUBSTITUTE_FOR)
CREATE (i4)-[:SUBSTITUTE_FOR {ratio: 1.0, note: 'Plant-based allergen swap'}]->(i3)
CREATE (i2)-[:SUBSTITUTE_FOR {ratio: 0.9, note: 'Bolder earthy dark profile fallback'}]->(i1);

// ============================================================================
// Sample GraphRAG Traversal Queries (Scenario 2 Demonstration)
// ============================================================================

// Query 1: Find all products and branches vulnerable to a Benguet Roaster supply disruption
// MATCH (s:Supplier {name: 'Benguet Highland Roasters'})<-[:SUPPLIED_BY]-(i:Ingredient)<-[:USES]-(r:Recipe)<-[:HAS_RECIPE]-(p:Product)-[:AVAILABLE_AT]->(b:Branch)
// RETURN s.name AS Supplier, i.name AS AtRiskIngredient, p.name AS ImpactedProduct, b.name AS ImpactedBranch;

// Query 2: Find ingredient substitution path for out-of-stock dairy
// MATCH (sub:Ingredient)-[rel:SUBSTITUTE_FOR]->(orig:Ingredient {name: 'Whole Fresh Dairy Milk'})
// RETURN orig.name AS Original, sub.name AS SuggestedSubstitute, rel.note AS Recommendation;
