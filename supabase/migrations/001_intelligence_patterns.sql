-- ============================================================================
-- Migration 001: Intelligence Patterns
-- LV Intelligence Layer - Tier 4
--
-- Stores aggregated pattern insights extracted from verification events.
-- Supports: violation trends, success patterns, market behavior analysis.
-- ============================================================================

-- Enable UUID extension if not exists
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- INTELLIGENCE PATTERNS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS intelligence_patterns (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  -- Pattern Identity
  pattern_type TEXT NOT NULL CHECK (pattern_type IN (
    'violation_trend',      -- Common/emerging violations
    'success_pattern',      -- What passes consistently
    'market_behavior',      -- Market-specific patterns
    'cultural_mismatch',    -- Cross-cultural friction points
    'remediation_pattern',  -- What fixes work
    'false_positive'        -- Firewall tuning data
  )),

  pattern_key TEXT NOT NULL,
  -- Unique identifier for this specific pattern
  -- Example: 'MY-health_supplement-cure_claim'

  -- Dimensions
  jurisdiction TEXT CHECK (jurisdiction IN ('CN', 'MY', 'SG', 'TW', 'TH', 'ID', 'PH', 'VN')),
  source_market TEXT CHECK (source_market IN ('CN', 'MY', 'SG', 'TW', 'TH', 'ID', 'PH', 'VN')),
  destination_market TEXT CHECK (destination_market IN ('CN', 'MY', 'SG', 'TW', 'TH', 'ID', 'PH', 'VN')),
  product_category TEXT CHECK (product_category IN (
    'health_supplement', 'traditional_medicine', 'cosmetics',
    'food_beverage', 'medical_device', 'general'
  )),

  -- Metrics
  occurrence_count INTEGER NOT NULL DEFAULT 1,
  first_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- Pattern Data (schema varies by pattern_type)
  pattern_data JSONB NOT NULL DEFAULT '{}',
  -- For 'violation_trend':
  -- {
  --   "rule_code": "MY-KKLIU-2023-4.2.1",
  --   "common_triggers": ["cure", "treat", "heal"],
  --   "avg_per_submission": 2.3,
  --   "trend": "increasing"
  -- }
  -- For 'success_pattern':
  -- {
  --   "passing_characteristics": ["has_disclaimer", "no_health_claims"],
  --   "avg_trust_score": 85
  -- }

  -- Derived Insights
  risk_assessment TEXT CHECK (risk_assessment IN ('low', 'medium', 'high', 'critical')),
  recommended_actions JSONB DEFAULT '[]',
  -- Suggested responses to this pattern

  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- Unique constraint: one pattern per type+key combination
  UNIQUE(pattern_type, pattern_key)
);

-- ============================================================================
-- INDEXES
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_type
  ON intelligence_patterns(pattern_type);

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_jurisdiction
  ON intelligence_patterns(jurisdiction);

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_markets
  ON intelligence_patterns(source_market, destination_market);

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_category
  ON intelligence_patterns(product_category);

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_occurrence
  ON intelligence_patterns(occurrence_count DESC);

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_risk
  ON intelligence_patterns(risk_assessment);

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_last_seen
  ON intelligence_patterns(last_seen_at DESC);

CREATE INDEX IF NOT EXISTS idx_intelligence_patterns_pattern_data
  ON intelligence_patterns USING gin(pattern_data);

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE intelligence_patterns ENABLE ROW LEVEL SECURITY;

-- Service role has full access
CREATE POLICY "Service role full access on intelligence_patterns"
  ON intelligence_patterns FOR ALL
  USING (auth.role() = 'service_role');

-- Public read access (patterns are aggregated, no PII)
CREATE POLICY "Public read access on intelligence_patterns"
  ON intelligence_patterns FOR SELECT
  USING (true);

-- ============================================================================
-- COMMENTS
-- ============================================================================

COMMENT ON TABLE intelligence_patterns IS 'Aggregated pattern insights from verification events (Tier 4 Intelligence Layer)';
COMMENT ON COLUMN intelligence_patterns.pattern_type IS 'Type of pattern: violation_trend, success_pattern, market_behavior, etc.';
COMMENT ON COLUMN intelligence_patterns.pattern_key IS 'Unique identifier for the specific pattern';
COMMENT ON COLUMN intelligence_patterns.pattern_data IS 'Pattern-specific data (schema varies by pattern_type)';
