-- ============================================================================
-- BrewLedger pgvector Semantic Embeddings & Retrieval Schema
-- Project: BrewLedger - Part 4: TO BE Data Architecture
-- Team: Team Ikigai | PUP Open University System (MSIT - October 2026)
-- Description: Vector embeddings for Menu, Supplier, Maintenance & SOPs
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS vector;

-- Table for semantic search across diverse domain entities
CREATE TABLE IF NOT EXISTS brewledger_embeddings (
    embedding_id SERIAL PRIMARY KEY,
    reference_id INT NOT NULL,              -- FK to product, supplier, maintenance, etc.
    source_type VARCHAR(50) NOT NULL,        -- 'menu_item', 'supplier', 'equipment_maintenance', 'sop'
    chunk_text TEXT NOT NULL,                -- The indexed natural language chunk
    metadata JSONB NOT NULL,                 -- Tags, categories, allergen flags, urgency
    model_version VARCHAR(50) DEFAULT 'text-embedding-3-small',
    embedding vector(384),                  -- 384-dimensional dense semantic vector
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- HNSW Vector Index for fast approximate nearest neighbor (ANN) search using cosine distance
CREATE INDEX IF NOT EXISTS idx_brewledger_embedding_hnsw 
ON brewledger_embeddings 
USING hnsw (embedding vector_cosine_ops) 
WITH (m = 16, ef_construction = 64);

-- Sample Semantic Seed Records (Chunk Texts & Metadata)
INSERT INTO brewledger_embeddings (reference_id, source_type, chunk_text, metadata) VALUES
(
    1, 
    'menu_item', 
    'Highland Espresso Double Shot. Single origin washed Arabica coffee beans harvested from 1,600 MASL in Atok Benguet. Intense notes of dark chocolate, toasted nuts, crisp citrus finish. Recommended for purist coffee lovers needing high alertness.',
    '{"category": "Espresso", "caffeine": "high", "origin": "Benguet", "allergens": []}'
),
(
    2, 
    'menu_item', 
    'Spanish Latte with Benguet Arabica. Sweet and velvety combination of double espresso, sweetened condensed cream, and whole dairy milk. Rich dessert-like profile suitable for afternoon rush.',
    '{"category": "Espresso", "sweetness": "high", "dairy": true, "allergens": ["dairy"]}'
),
(
    3, 
    'menu_item', 
    'Barista Oat Milk Cappuccino. Completely lactose-free and plant-based. Steamed barista-formula oat milk producing glossy microfoam layered over highland roast espresso.',
    '{"category": "Espresso", "dietary": "vegan", "allergens": ["gluten_trace"], "plant_based": true}'
),
(
    4, 
    'menu_item', 
    'Batangas Barako Cold Brew. 18-hour cold steeped heirloom Liberica beans from Lipa Batangas. Smoky, woody, jackfruit nuances with heavy body and high caffeine kick.',
    '{"category": "Cold Brew", "roast": "dark", "origin": "Batangas", "heritage": true}'
),
(
    1, 
    'supplier', 
    'Benguet Highland Roasters. Direct trade cooperative supplying specialty Arabica beans. 3-day delivery window to NCR branches. High reliability score 98%. Contact: orders@benguethighlands.ph',
    '{"supplier_id": 1, "tier": "gold", "lead_time_days": 3, "reliability": 0.98}'
),
(
    201, 
    'equipment_maintenance', 
    'La Marzocco Linea PB Espresso Machine quarterly preventive maintenance protocol: Replace 8.5mm group gaskets, descale boiler heat exchangers, calibrate flow meters to 200ml/30s, verify pump pressure at 9.0 bar.',
    '{"equipment_id": 1, "vendor": "Caffetech Solutions", "interval_months": 3, "criticality": "high"}'
);

-- ============================================================================
-- GraphRAG / Semantic Vector Search Query Example (Cosine Similarity)
-- ============================================================================
-- Find the top 3 items semantically closest to a user query:
--
-- SELECT 
--     reference_id,
--     source_type,
--     chunk_text,
--     metadata,
--     1 - (embedding <=> '[... 384 float dimensions ...]'::vector) AS similarity_score
-- FROM brewledger_embeddings
-- WHERE source_type = 'menu_item'
-- ORDER BY embedding <=> '[...]'::vector
-- LIMIT 3;
