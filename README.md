# LV Intelligence Layer

AI/ML ready, semantic-context understanding Layer for the Longevity Valley Silk Road Trust ecosystem.

**Version:** 1.0.0
**Status:** In Development
**Repository:** https://github.com/longevityvalleykeith/LVIntelligenceLayer

---

## Overview

The Intelligence Layer (Tier 4) is the "accumulator" in the 5-tier Silk Road architecture. It consumes verification events from the Trust Layer, extracts patterns, and generates actionable insights for compliance optimization.

```
┌─────────────────────────────────────────────────────────────────────┐
│                    TIER 4: INTELLIGENCE LAYER                       │
│                    (Pattern Accumulation)                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────────┐    ┌──────────────────┐    ┌─────────────────┐  │
│  │  Event       │───▶│  Pattern         │───▶│  Market         │  │
│  │  Consumer    │    │  Analyzer        │    │  Benchmarks     │  │
│  └──────────────┘    └──────────────────┘    └─────────────────┘  │
│         │                    │                       │             │
│         ▼                    ▼                       ▼             │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │              Intelligence Patterns Database                   │ │
│  │  • Violation Trends      • Success Patterns                  │ │
│  │  • Market Behavior       • Remediation Effectiveness         │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
              ┌───────────────────────────────┐
              │       OUTPUTS                  │
              │  • Pattern Insights            │
              │  • Benchmark Reports           │
              │  • Risk Alerts                 │
              │  • Compliance Recommendations  │
              └───────────────────────────────┘
```

---

## Key Capabilities

| Capability | Description |
|------------|-------------|
| **Violation Trend Detection** | Identify emerging compliance issues before they scale |
| **Success Pattern Recognition** | Learn what content passes consistently |
| **Market Behavior Analysis** | Understand corridor-specific compliance patterns |
| **Remediation Effectiveness** | Track which fixes actually work |
| **False Positive Detection** | Tune firewall rules based on patterns |
| **Benchmark Generation** | Corridor metrics, first-pass rates, remediation cycles |

---

## Architecture

### Data Flow

```
Trust Layer (verification_events)
         │
         │ Event Stream
         ▼
┌─────────────────────────┐
│    Event Consumer       │  ← Async consumer (no blocking)
│    (Batch Processing)   │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│   Pattern Analyzer      │  ← ML/Statistical analysis
│   • Trend detection     │
│   • Anomaly detection   │
│   • Clustering          │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│  Benchmark Calculator   │  ← Aggregation engine
│  • Corridor metrics     │
│  • Time-series analysis │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│   Intelligence Store    │
│   • intelligence_patterns│
│   • market_benchmarks   │
└─────────────────────────┘
```

### Integration with Trust Layer

```typescript
// Intelligence Layer READS from Trust Layer
const events = await trustLayerClient.getVerificationEvents({
  since: lastProcessedTimestamp,
  limit: 1000,
});

// Intelligence Layer WRITES to its own tables
await intelligenceStore.upsertPattern(pattern);
await intelligenceStore.updateBenchmark(benchmark);
```

**Important:** The Intelligence Layer does NOT create verification_events. It only reads them.

---

## Project Structure

```
LVIntelligenceLayer/
├── src/
│   ├── types/
│   │   └── index.ts              # Type definitions
│   │
│   ├── consumers/
│   │   ├── eventConsumer.ts      # Batch event ingestion
│   │   └── index.ts
│   │
│   ├── analyzers/
│   │   ├── patternAnalyzer.ts    # Core pattern detection
│   │   ├── trendAnalyzer.ts      # Time-series trends
│   │   ├── anomalyDetector.ts    # Outlier detection
│   │   └── index.ts
│   │
│   ├── calculators/
│   │   ├── benchmarkCalculator.ts # Aggregation engine
│   │   ├── corridorMetrics.ts     # Market corridor stats
│   │   └── index.ts
│   │
│   ├── store/
│   │   ├── intelligenceStore.ts   # Pattern storage
│   │   ├── benchmarkStore.ts      # Benchmark storage
│   │   └── index.ts
│   │
│   ├── jobs/
│   │   ├── dailyPatternExtraction.ts
│   │   ├── weeklyBenchmarkCalc.ts
│   │   └── index.ts
│   │
│   ├── api/
│   │   ├── routes.ts              # REST endpoints
│   │   └── index.ts
│   │
│   └── index.ts                   # Main entry point
│
├── supabase/
│   └── migrations/
│       ├── 001_intelligence_patterns.sql
│       └── 002_market_benchmarks.sql
│
├── tests/
│   ├── analyzers/
│   ├── calculators/
│   └── integration/
│
├── docs/
│   ├── HANDOVER_DEV_SPEC.md
│   ├── IMPLEMENTATION_ROADMAP.md
│   └── API_REFERENCE.md
│
├── package.json
├── tsconfig.json
└── README.md
```

---

## Quick Start

```bash
# Clone repository
git clone https://github.com/longevityvalleykeith/LVIntelligenceLayer.git
cd LVIntelligenceLayer

# Install dependencies
npm install

# Set up environment
cp .env.example .env
# Edit .env with your Supabase credentials

# Run migrations
npm run db:migrate

# Start development
npm run dev

# Run tests
npm test
```

---

## Environment Variables

```bash
# Supabase (Intelligence Layer DB)
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_KEY=your-service-key

# Trust Layer Connection (read-only)
TRUST_LAYER_SUPABASE_URL=https://trust-layer.supabase.co
TRUST_LAYER_SUPABASE_KEY=your-read-only-key

# Processing Config
BATCH_SIZE=1000
PATTERN_THRESHOLD=5
BENCHMARK_CALCULATION_DAY=Sunday

# Logging
LOG_LEVEL=info
```

---

## Database Schema

### intelligence_patterns

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| pattern_type | TEXT | violation_trend, success_pattern, market_behavior, etc. |
| pattern_key | TEXT | Unique pattern identifier |
| jurisdiction | TEXT | Market code (MY, SG, CN, etc.) |
| source_market | TEXT | Origin market |
| destination_market | TEXT | Target market |
| product_category | TEXT | health_supplement, cosmetics, etc. |
| occurrence_count | INTEGER | How many times seen |
| first_seen_at | TIMESTAMPTZ | First occurrence |
| last_seen_at | TIMESTAMPTZ | Most recent |
| pattern_data | JSONB | Pattern-specific data |
| risk_assessment | TEXT | low, medium, high, critical |
| recommended_actions | JSONB | Suggested responses |

### market_benchmarks

| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| corridor | TEXT | Format: SOURCE-DESTINATION |
| product_category | TEXT | Product type |
| time_period | TEXT | YYYY-QN or YYYY-MM |
| total_submissions | INTEGER | Volume |
| unique_brands | INTEGER | Brand count |
| first_pass_rate | DECIMAL | % passing first time |
| avg_remediation_cycles | DECIMAL | Average retry count |
| violation_distribution | JSONB | Violation type percentages |
| common_violations | JSONB | Top N violations |
| emerging_risks | JSONB | New risk signals |
| opportunity_signals | JSONB | Optimization opportunities |

---

## API Endpoints

### Pattern Queries

```http
GET /api/patterns
GET /api/patterns/:patternType
GET /api/patterns/corridor/:corridor
GET /api/patterns/trending
```

### Benchmark Queries

```http
GET /api/benchmarks
GET /api/benchmarks/:corridor
GET /api/benchmarks/:corridor/:period
GET /api/benchmarks/compare
```

### Analytics

```http
GET /api/analytics/top-violations
GET /api/analytics/risk-assessment
GET /api/analytics/remediation-effectiveness
POST /api/analytics/custom-query
```

---

## Related Repositories

| Repository | Description |
|------------|-------------|
| [LongevityValleyTrustLayer](https://github.com/longevityvalleykeith/LongevityValleyTrustLayer) | Trust Layer (Tiers 1-3) |
| [Longevity Valley Brand Vision](https://github.com/longevityvalleykeith/longevity-valley-brand-vision) | Frontend application |

---

## Contributing

1. Create a feature branch
2. Make changes
3. Run tests: `npm test`
4. Run type check: `npm run typecheck`
5. Create PR

---

## License

Proprietary - Longevity Valley
