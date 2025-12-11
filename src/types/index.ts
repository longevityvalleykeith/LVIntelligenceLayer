/**
 * LV Intelligence Layer - Type Definitions
 *
 * These types define the contracts for the Intelligence Layer,
 * based on the Longevity Silk Road Master Scheme Tier 4.
 *
 * @module types
 */

// ============================================================================
// COMMON TYPES
// ============================================================================

export type UUID = string;
export type ISO8601 = string;
export type SHA256Hash = `sha256:${string}`;

export type MarketCode = 'CN' | 'MY' | 'SG' | 'TW' | 'TH' | 'ID' | 'PH' | 'VN';

export type ProductCategory =
  | 'health_supplement'
  | 'traditional_medicine'
  | 'cosmetics'
  | 'food_beverage'
  | 'medical_device'
  | 'general';

export type ContentType = 'text' | 'image' | 'video' | 'url' | 'document' | 'listing';

export type Status = 'pass' | 'fail' | 'pending' | 'transformed' | 'error';

export type Severity = 'critical' | 'high' | 'medium' | 'low';

export type Checkpoint = 'PROVENANCE' | 'COMPLIANCE' | 'CLEARANCE';

export type NextAction = 'PROCEED' | 'REMEDIATE' | 'BLOCK' | 'MANUAL_REVIEW';

// ============================================================================
// VERIFICATION EVENT (from Trust Layer - READ ONLY)
// ============================================================================

export interface VerificationEvent {
  id: UUID;
  event_id: string; // Format: LV-{YYYYMMDD}-{nanoid}

  // Classification
  event_type: string;
  event_source: string;
  checkpoint: Checkpoint | null;

  // Content
  content_hash: string;
  content_type: ContentType;

  // Actor
  actor_type: 'agent' | 'user' | 'system' | 'partner';
  actor_id: string;

  // Partner Context
  partner_id: string | null;

  // Context
  source_market: MarketCode | null;
  destination_market: MarketCode | null;
  product_category: ProductCategory | null;
  pipeline_run_id: UUID | null;

  // Result
  status: Status;
  result_data: {
    violations?: Violation[];
    trust_score?: number;
    score_breakdown?: ScoreBreakdown;
    [key: string]: unknown;
  };

  // Trust Score
  trust_score: number | null;
  confidence_score: number | null;

  // Routing
  next_action: NextAction | null;

  // Timestamps
  created_at: ISO8601;
}

export interface Violation {
  rule_code: string;
  severity: Severity;
  category: string;
  matched_text: string;
  explanation: string;
  remediation: string;
}

export interface ScoreBreakdown {
  total: number;
  provenance_score: number;
  compliance_score: number;
  clearance_score: number;
  deductions: Array<{
    rule_code: string;
    points_deducted: number;
    reason: string;
  }>;
}

// ============================================================================
// PATTERN TYPES
// ============================================================================

export type PatternType =
  | 'violation_trend' // Common/emerging violations
  | 'success_pattern' // What passes consistently
  | 'market_behavior' // Market-specific patterns
  | 'cultural_mismatch' // Cross-cultural friction points
  | 'remediation_pattern' // What fixes work
  | 'false_positive'; // Firewall tuning data

export type TrendDirection = 'increasing' | 'stable' | 'decreasing';

export type RiskAssessment = 'low' | 'medium' | 'high' | 'critical';

export type Significance = 'low' | 'medium' | 'high';

// ============================================================================
// INTELLIGENCE PATTERN
// ============================================================================

export interface IntelligencePattern {
  id: UUID;
  pattern_type: PatternType;
  pattern_key: string; // Unique identifier, e.g., 'MY-health_supplement-cure_claim'

  // Dimensions
  jurisdiction: MarketCode | null;
  source_market: MarketCode | null;
  destination_market: MarketCode | null;
  product_category: ProductCategory | null;

  // Metrics
  occurrence_count: number;
  first_seen_at: ISO8601;
  last_seen_at: ISO8601;

  // Pattern-specific data
  pattern_data: PatternData;

  // Derived insights
  risk_assessment: RiskAssessment | null;
  recommended_actions: string[] | null;

  // Timestamps
  created_at: ISO8601;
  updated_at: ISO8601;
}

export interface PatternData {
  // For violation_trend
  rule_code?: string;
  common_triggers?: string[];
  avg_per_submission?: number;
  trend?: TrendDirection;

  // For success_pattern
  passing_characteristics?: string[];
  common_content_type?: ContentType;
  avg_trust_score?: number;

  // For market_behavior
  deviation_from_baseline?: number;
  comparison_corridors?: string[];

  // For remediation_pattern
  fix_success_rate?: number;
  common_fixes?: string[];
  avg_cycles_to_fix?: number;

  // For false_positive
  override_count?: number;
  override_reasons?: string[];

  // Extensible
  [key: string]: unknown;
}

export interface IntelligencePatternInput {
  pattern_type: PatternType;
  pattern_key: string;
  jurisdiction?: MarketCode;
  source_market?: MarketCode;
  destination_market?: MarketCode;
  product_category?: ProductCategory;
  occurrence_count: number;
  pattern_data: PatternData;
  risk_assessment?: RiskAssessment;
  recommended_actions?: string[];
}

// ============================================================================
// MARKET BENCHMARK
// ============================================================================

export interface MarketBenchmark {
  id: UUID;

  // Scope
  corridor: string; // Format: {SOURCE}-{DESTINATION}, e.g., 'MY-CN'
  product_category: ProductCategory;
  time_period: string; // Format: 'YYYY-QN' or 'YYYY-MM'

  // Volume metrics
  total_submissions: number;
  unique_brands: number;

  // Quality metrics
  first_pass_rate: number; // 0.0 - 1.0
  avg_remediation_cycles: number;

  // Violation distribution
  violation_distribution: Record<string, number>; // { "health_claim": 0.35, ... }
  common_violations: string[];

  // Insights
  emerging_risks: string[];
  opportunity_signals: string[];

  // Metadata
  calculated_at: ISO8601;
  event_count_basis: number;
}

export interface MarketBenchmarkInput {
  corridor: string;
  product_category: ProductCategory;
  time_period: string;
  total_submissions: number;
  unique_brands: number;
  first_pass_rate: number;
  avg_remediation_cycles: number;
  violation_distribution: Record<string, number>;
  common_violations: string[];
  emerging_risks?: string[];
  opportunity_signals?: string[];
  event_count_basis: number;
}

// ============================================================================
// ANALYSIS CONTRACTS
// ============================================================================

export interface IntelligenceInput {
  events: VerificationEvent[];
  time_window?: {
    start: ISO8601;
    end: ISO8601;
  };
  analysis_types?: Array<
    | 'violation_trends'
    | 'success_patterns'
    | 'market_behavior'
    | 'remediation_effectiveness'
  >;
}

export interface PatternInsight {
  pattern_type: PatternType;
  pattern_key: string;
  occurrence_count: number;
  trend: TrendDirection;
  jurisdiction?: MarketCode;
  corridor?: string;
  product_category?: ProductCategory;
  significance: Significance;
  description: string;
  recommended_actions: string[];
}

export interface BenchmarkUpdate {
  corridor: string;
  product_category: ProductCategory;
  time_period: string;
  metrics: {
    total_submissions: number;
    first_pass_rate: number;
    avg_remediation_cycles: number;
    top_violations: string[];
  };
}

export interface IntelligenceOutput {
  new_patterns: PatternInsight[];
  updated_patterns: PatternInsight[];
  benchmark_updates: BenchmarkUpdate[];
  alerts: Alert[];
  events_processed: number;
  processing_time_ms: number;
}

export interface Alert {
  severity: 'info' | 'warning' | 'critical';
  message: string;
  related_pattern?: string;
  timestamp: ISO8601;
}

// ============================================================================
// CONSUMER TYPES
// ============================================================================

export interface EventConsumerConfig {
  batchSize: number;
  pollIntervalMs: number;
  maxRetries: number;
}

export interface ConsumedBatch {
  events: VerificationEvent[];
  lastEventId: string;
  processedAt: ISO8601;
  batchNumber: number;
}

export interface ConsumerCursor {
  last_event_id: string;
  last_processed_at: ISO8601;
  events_processed_total: number;
}

// ============================================================================
// API TYPES
// ============================================================================

export interface PatternFilter {
  pattern_type?: PatternType;
  jurisdiction?: MarketCode;
  corridor?: string;
  product_category?: ProductCategory;
  risk_assessment?: RiskAssessment;
  since?: ISO8601;
  limit?: number;
  offset?: number;
}

export interface BenchmarkFilter {
  corridor?: string;
  product_category?: ProductCategory;
  time_period?: string;
  limit?: number;
  offset?: number;
}

export interface BenchmarkComparison {
  corridors: string[];
  time_period: string;
  benchmarks: MarketBenchmark[];
  insights: {
    best_performer: string;
    worst_performer: string;
    biggest_gap: {
      metric: string;
      corridors: [string, string];
      difference: number;
    };
  };
}

// ============================================================================
// HEALTH CHECK
// ============================================================================

export interface HealthStatus {
  status: 'healthy' | 'degraded' | 'unhealthy';
  components: {
    trustLayerConnection: boolean;
    databaseConnection: boolean;
    lastEventProcessed: ISO8601 | null;
    lastBenchmarkCalculated: ISO8601 | null;
  };
  version: string;
  uptime: number;
}
