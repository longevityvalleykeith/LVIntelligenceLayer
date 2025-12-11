-- ============================================================================
-- Migration 002: Market Benchmarks
-- LV Intelligence Layer - Tier 4
--
-- Stores aggregated corridor statistics for market performance analysis.
-- Supports: first-pass rates, remediation cycles, violation distribution.
-- ============================================================================

-- ============================================================================
-- MARKET BENCHMARKS TABLE
-- ============================================================================

CREATE TABLE IF NOT EXISTS market_benchmarks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

  -- Scope
  corridor TEXT NOT NULL,
  -- Format: {SOURCE}-{DESTINATION}
  -- Example: 'CN-MY', 'MY-SG'

  product_category TEXT NOT NULL CHECK (product_category IN (
    'health_supplement', 'traditional_medicine', 'cosmetics',
    'food_beverage', 'medical_device', 'general'
  )),

  time_period TEXT NOT NULL,
  -- Format: 'YYYY-QN' or 'YYYY-MM'
  -- Example: '2025-Q1', '2025-12'

  -- Volume Metrics
  total_submissions INTEGER NOT NULL DEFAULT 0,
  unique_brands INTEGER NOT NULL DEFAULT 0,

  -- Quality Metrics
  first_pass_rate DECIMAL(5,4) CHECK (first_pass_rate >= 0 AND first_pass_rate <= 1),
  -- Percentage passing on first submission (0.0 - 1.0)

  avg_remediation_cycles DECIMAL(4,2),
  -- Average number of firewall passes needed

  -- Violation Distribution
  violation_distribution JSONB NOT NULL DEFAULT '{}',
  -- Schema:
  -- {
  --   "health_claim": 0.35,
  --   "missing_disclaimer": 0.28,
  --   "testimonial": 0.15,
  --   ...
  -- }

  common_violations JSONB NOT NULL DEFAULT '[]',
  -- Top N violation types as array

  -- Insights
  emerging_risks JSONB DEFAULT '[]',
  -- New risk signals detected

  opportunity_signals JSONB DEFAULT '[]',
  -- Optimization opportunities

  -- Calculation Metadata
  calculated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  event_count_basis INTEGER,
  -- How many events this was calculated from

  -- Unique constraint: one benchmark per corridor+category+period
  UNIQUE(corridor, product_category, time_period)
);

-- ============================================================================
-- INDEXES
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_market_benchmarks_corridor
  ON market_benchmarks(corridor);

CREATE INDEX IF NOT EXISTS idx_market_benchmarks_category
  ON market_benchmarks(product_category);

CREATE INDEX IF NOT EXISTS idx_market_benchmarks_period
  ON market_benchmarks(time_period DESC);

CREATE INDEX IF NOT EXISTS idx_market_benchmarks_first_pass_rate
  ON market_benchmarks(first_pass_rate DESC);

CREATE INDEX IF NOT EXISTS idx_market_benchmarks_calculated
  ON market_benchmarks(calculated_at DESC);

CREATE INDEX IF NOT EXISTS idx_market_benchmarks_violations
  ON market_benchmarks USING gin(violation_distribution);

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE market_benchmarks ENABLE ROW LEVEL SECURITY;

-- Service role has full access
CREATE POLICY "Service role full access on market_benchmarks"
  ON market_benchmarks FOR ALL
  USING (auth.role() = 'service_role');

-- Public read access (benchmarks are aggregated, no PII)
CREATE POLICY "Public read access on market_benchmarks"
  ON market_benchmarks FOR SELECT
  USING (true);

-- ============================================================================
-- CONSUMER CURSOR TABLE (for tracking event consumption)
-- ============================================================================

CREATE TABLE IF NOT EXISTS consumer_cursors (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  consumer_name TEXT NOT NULL UNIQUE,
  last_event_id TEXT NOT NULL,
  last_processed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  events_processed_total BIGINT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE consumer_cursors ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Service role full access on consumer_cursors"
  ON consumer_cursors FOR ALL
  USING (auth.role() = 'service_role');

-- ============================================================================
-- COMMENTS
-- ============================================================================

COMMENT ON TABLE market_benchmarks IS 'Aggregated corridor statistics for market performance analysis (Tier 4 Intelligence Layer)';
COMMENT ON COLUMN market_benchmarks.corridor IS 'Market corridor in format SOURCE-DESTINATION (e.g., MY-CN)';
COMMENT ON COLUMN market_benchmarks.first_pass_rate IS 'Percentage of submissions passing on first attempt (0.0 - 1.0)';
COMMENT ON COLUMN market_benchmarks.violation_distribution IS 'Distribution of violation types as percentages';

COMMENT ON TABLE consumer_cursors IS 'Tracks event consumption progress for resumption';
