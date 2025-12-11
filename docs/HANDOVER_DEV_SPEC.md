# Intelligence Layer - Developer Handover Specification

**Document Version:** 1.0.0
**Last Updated:** 2025-12-11
**Status:** Active Development

---

## 1. Executive Summary

The Intelligence Layer is Tier 4 of the Longevity Valley Silk Road architecture. It operates as an **asynchronous consumer** of verification events from the Trust Layer, extracting patterns and generating benchmarks without blocking the main validation pipeline.

### Key Principle

```
The Intelligence Layer does NOT create verification_events.
It READS from verification_events and WRITES to:
  - intelligence_patterns
  - market_benchmarks
```

---

## 2. System Context

### 2.1 Position in Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         SILK ROAD ARCHITECTURE                          │
├─────────────────────────────────────────────────────────────────────────┤
│  TIER 1: Data Layer (Supabase)                                         │
│  TIER 2: Infrastructure Layer (Gates, Ledger, Security)                │
│  TIER 3: Compliance Layer (KKLIU, HSA, China Ad Law)                   │
│  TIER 4: Intelligence Layer ← YOU ARE HERE                             │
│  TIER 5: Partner Layer (Multi-tenant, API Management)                  │
└─────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Dependencies

| Dependency | Type | Purpose |
|------------|------|---------|
| Trust Layer | Read-only | Source of verification_events |
| Supabase | Read/Write | Intelligence Layer database |
| Node.js 20+ | Runtime | TypeScript execution |

---

## 3. Core Components

### 3.1 Event Consumer (`src/consumers/eventConsumer.ts`)

**Purpose:** Batch ingestion of verification events from Trust Layer.

```typescript
interface EventConsumerConfig {
  batchSize: number;      // Default: 1000
  pollInterval: number;   // Milliseconds between polls
  maxRetries: number;     // Retry on failure
}

interface ConsumedBatch {
  events: VerificationEvent[];
  lastEventId: string;
  processedAt: string;
}
```

**Behavior:**
- Polls Trust Layer for new events since last processed
- Processes in batches to avoid memory issues
- Maintains cursor (lastEventId) for resumption
- Does NOT modify source data

### 3.2 Pattern Analyzer (`src/analyzers/patternAnalyzer.ts`)

**Purpose:** Extract patterns from event batches.

```typescript
interface PatternAnalyzerInput {
  events: VerificationEvent[];
  analysisTypes: PatternType[];
}

type PatternType =
  | 'violation_trend'      // Common/emerging violations
  | 'success_pattern'      // What passes consistently
  | 'market_behavior'      // Market-specific patterns
  | 'cultural_mismatch'    // Cross-cultural friction
  | 'remediation_pattern'  // What fixes work
  | 'false_positive';      // Firewall tuning data

interface PatternAnalyzerOutput {
  newPatterns: IntelligencePattern[];
  updatedPatterns: IntelligencePattern[];
  alerts: Alert[];
}
```

**Analysis Methods:**

| Pattern Type | Method | Threshold |
|--------------|--------|-----------|
| violation_trend | Frequency counting + time decay | 5+ occurrences |
| success_pattern | Clustering of passing submissions | 80%+ similarity |
| market_behavior | Market-grouped aggregation | Per corridor |
| remediation_pattern | Before/after comparison | Fixed violations |
| false_positive | Manual override tracking | 3+ overrides |

### 3.3 Benchmark Calculator (`src/calculators/benchmarkCalculator.ts`)

**Purpose:** Generate corridor-level statistics.

```typescript
interface BenchmarkCalculatorInput {
  corridor: string;           // Format: 'MY-CN'
  productCategory: string;
  timePeriod: string;         // Format: '2025-Q1' or '2025-12'
  events: VerificationEvent[];
}

interface CalculatedBenchmark {
  corridor: string;
  productCategory: string;
  timePeriod: string;
  metrics: {
    totalSubmissions: number;
    uniqueBrands: number;
    firstPassRate: number;         // 0.0 - 1.0
    avgRemediationCycles: number;
    topViolations: string[];
  };
  distribution: {
    violationType: Record<string, number>;  // Percentage
    severity: Record<string, number>;
    outcome: Record<string, number>;
  };
  insights: {
    emergingRisks: string[];
    opportunitySignals: string[];
  };
}
```

### 3.4 Intelligence Store (`src/store/intelligenceStore.ts`)

**Purpose:** Persist patterns and benchmarks.

```typescript
interface IntelligenceStore {
  // Patterns
  upsertPattern(pattern: IntelligencePattern): Promise<void>;
  getPatterns(filter: PatternFilter): Promise<IntelligencePattern[]>;
  getTrendingPatterns(limit: number): Promise<IntelligencePattern[]>;

  // Benchmarks
  upsertBenchmark(benchmark: MarketBenchmark): Promise<void>;
  getBenchmark(corridor: string, period: string): Promise<MarketBenchmark>;
  compareBenchmarks(corridors: string[], period: string): Promise<BenchmarkComparison>;
}
```

---

## 4. Data Contracts

### 4.1 Input: VerificationEvent (from Trust Layer)

```typescript
interface VerificationEvent {
  id: string;
  event_id: string;           // LV-{YYYYMMDD}-{nanoid}
  event_type: EventType;
  event_source: string;
  checkpoint: 'PROVENANCE' | 'COMPLIANCE' | 'CLEARANCE';
  content_hash: string;
  content_type: ContentType;
  source_market: MarketCode;
  destination_market: MarketCode;
  product_category: ProductCategory;
  status: 'pass' | 'fail' | 'pending';
  result_data: {
    violations?: Violation[];
    trust_score?: number;
    score_breakdown?: ScoreBreakdown;
  };
  next_action: 'PROCEED' | 'REMEDIATE' | 'BLOCK' | 'MANUAL_REVIEW';
  created_at: string;
}
```

### 4.2 Output: IntelligencePattern

```typescript
interface IntelligencePattern {
  id: string;
  pattern_type: PatternType;
  pattern_key: string;        // e.g., 'MY-health_supplement-cure_claim'

  // Dimensions
  jurisdiction: MarketCode | null;
  source_market: MarketCode | null;
  destination_market: MarketCode | null;
  product_category: ProductCategory | null;

  // Metrics
  occurrence_count: number;
  first_seen_at: string;
  last_seen_at: string;

  // Pattern-specific data
  pattern_data: {
    rule_code?: string;
    common_triggers?: string[];
    avg_per_submission?: number;
    trend?: 'increasing' | 'stable' | 'decreasing';
    [key: string]: unknown;
  };

  // Insights
  risk_assessment: 'low' | 'medium' | 'high' | 'critical';
  recommended_actions: string[];
}
```

### 4.3 Output: MarketBenchmark

```typescript
interface MarketBenchmark {
  id: string;
  corridor: string;           // 'MY-CN'
  product_category: string;
  time_period: string;        // '2025-Q1'

  // Volume
  total_submissions: number;
  unique_brands: number;

  // Quality
  first_pass_rate: number;    // 0.0 - 1.0
  avg_remediation_cycles: number;

  // Distribution
  violation_distribution: Record<string, number>;
  common_violations: string[];

  // Insights
  emerging_risks: string[];
  opportunity_signals: string[];

  // Metadata
  calculated_at: string;
  event_count_basis: number;
}
```

---

## 5. Processing Pipeline

### 5.1 Daily Pattern Extraction

```
┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│   Event          │────▶│   Pattern        │────▶│   Intelligence   │
│   Consumer       │     │   Analyzer       │     │   Store          │
└──────────────────┘     └──────────────────┘     └──────────────────┘
        │                         │                        │
        ▼                         ▼                        ▼
  Read events from          Detect patterns          Upsert patterns
  last 24 hours             by type                  to database
```

**Schedule:** Daily at 02:00 UTC
**Expected Duration:** 5-15 minutes depending on volume

### 5.2 Weekly Benchmark Calculation

```
┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│   Event          │────▶│   Benchmark      │────▶│   Benchmark      │
│   Aggregator     │     │   Calculator     │     │   Store          │
└──────────────────┘     └──────────────────┘     └──────────────────┘
        │                         │                        │
        ▼                         ▼                        ▼
  Group events by           Calculate metrics         Store benchmarks
  corridor + category       for each group            by period
```

**Schedule:** Weekly on Sunday at 04:00 UTC
**Expected Duration:** 15-30 minutes

---

## 6. Error Handling

### 6.1 Consumer Errors

| Error | Recovery |
|-------|----------|
| Connection timeout | Exponential backoff, max 5 retries |
| Invalid event format | Skip event, log warning |
| Batch too large | Reduce batch size, retry |

### 6.2 Analysis Errors

| Error | Recovery |
|-------|----------|
| Insufficient data | Skip pattern type, continue others |
| Calculation overflow | Cap at max values |
| Pattern conflict | Merge with existing, log |

### 6.3 Store Errors

| Error | Recovery |
|-------|----------|
| Unique constraint | Update instead of insert |
| Connection failure | Queue for retry |
| Transaction timeout | Rollback, retry smaller batch |

---

## 7. Testing Strategy

### 7.1 Unit Tests

```typescript
// Pattern Analyzer
describe('PatternAnalyzer', () => {
  it('should detect violation trends above threshold');
  it('should identify success patterns with clustering');
  it('should calculate trend direction correctly');
  it('should handle empty event batches');
});

// Benchmark Calculator
describe('BenchmarkCalculator', () => {
  it('should calculate first-pass rate accurately');
  it('should aggregate by corridor correctly');
  it('should identify top violations');
});
```

### 7.2 Integration Tests

```typescript
describe('Intelligence Pipeline', () => {
  it('should process events end-to-end');
  it('should persist patterns to database');
  it('should update existing patterns');
  it('should generate weekly benchmarks');
});
```

### 7.3 Test Data

Use Trust Layer verification events from staging environment:
- Minimum 1000 events for pattern detection
- Multiple corridors (MY-CN, MY-SG, CN-MY)
- Mix of pass/fail outcomes

---

## 8. Monitoring

### 8.1 Key Metrics

| Metric | Target | Alert Threshold |
|--------|--------|-----------------|
| Events processed/day | 10,000+ | < 1,000 |
| Pattern detection latency | < 5 min | > 15 min |
| Benchmark calculation time | < 30 min | > 60 min |
| Store write success rate | > 99% | < 95% |

### 8.2 Health Checks

```typescript
// GET /health
{
  status: 'healthy' | 'degraded' | 'unhealthy',
  components: {
    trustLayerConnection: boolean,
    databaseConnection: boolean,
    lastEventProcessed: string,
    lastBenchmarkCalculated: string
  }
}
```

---

## 9. Security Considerations

### 9.1 Access Control

- Intelligence Layer uses **read-only** key for Trust Layer
- Write access only to intelligence_patterns and market_benchmarks
- API endpoints require authentication

### 9.2 Data Handling

- No PII stored in patterns (only aggregates)
- Benchmarks contain only statistical data
- Audit log for all pattern updates

---

## 10. Deployment

### 10.1 Environment Variables

```bash
# Required
SUPABASE_URL=
SUPABASE_SERVICE_KEY=
TRUST_LAYER_SUPABASE_URL=
TRUST_LAYER_SUPABASE_KEY=

# Optional
BATCH_SIZE=1000
POLL_INTERVAL_MS=60000
LOG_LEVEL=info
```

### 10.2 Migration Steps

1. Run database migrations
2. Set environment variables
3. Deploy application
4. Verify health check
5. Run initial pattern extraction manually
6. Enable scheduled jobs

---

## 11. Contact

For questions about this specification:
- **Trust Layer Integration:** Trust Layer team
- **Data Schema:** Data Architecture team
- **Deployment:** DevOps team
