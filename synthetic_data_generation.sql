create or replace database braze_agent;
create schema synthetic;
use schema synthetic;

-- create the table to hold our changelog data
CREATE OR REPLACE TABLE CAMPAIGN_CHANGELOGS (
    ID VARCHAR(16777216),
	TIME NUMBER(38,0),
	APP_GROUP_ID VARCHAR(16777216),
	API_ID VARCHAR(16777216) PRIMARY KEY,  -- Primary key for relationships
	NAME VARCHAR(16777216),
	CONVERSION_BEHAVIORS ARRAY,
	ACTIONS ARRAY
);

-- create the table to hold our email send data
CREATE OR REPLACE TABLE EMAIL_SENDS (
    ID VARCHAR(16777216) PRIMARY KEY,  -- Primary key
	USER_ID VARCHAR(16777216),
	EXTERNAL_USER_ID VARCHAR(16777216),
	DEVICE_ID VARCHAR(16777216),
	APP_GROUP_ID VARCHAR(16777216),
	APP_GROUP_API_ID VARCHAR(16777216),
	TIME TIMESTAMP_LTZ(9),
	DISPATCH_ID VARCHAR(16777216),
	SEND_ID VARCHAR(16777216),
	CAMPAIGN_ID VARCHAR(16777216),
	CAMPAIGN_API_ID VARCHAR(16777216),
	MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_ID VARCHAR(16777216),
	CANVAS_API_ID VARCHAR(16777216),
	CANVAS_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_STEP_API_ID VARCHAR(16777216),
	CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	GENDER VARCHAR(16777216),
	COUNTRY VARCHAR(16777216),
	TIMEZONE VARCHAR(16777216),
	LANGUAGE VARCHAR(16777216),
	EMAIL_ADDRESS VARCHAR(16777216),
	IP_POOL VARCHAR(16777216),
	MESSAGE_EXTRAS VARCHAR(16777216),
	ESP VARCHAR(16777216),
	FROM_DOMAIN VARCHAR(16777216),
	SF_CREATED_AT TIMESTAMP_LTZ(9)
);

-- create the table to hold our email open data
CREATE OR REPLACE TABLE EMAIL_OPENS (
    ID VARCHAR(16777216),
	USER_ID VARCHAR(16777216),
	EXTERNAL_USER_ID VARCHAR(16777216),
	DEVICE_ID VARCHAR(16777216),
	APP_GROUP_ID VARCHAR(16777216),
	APP_GROUP_API_ID VARCHAR(16777216),
	TIME TIMESTAMP_LTZ(9),
	DISPATCH_ID VARCHAR(16777216),
	SEND_ID VARCHAR(16777216),
	CAMPAIGN_ID VARCHAR(16777216),
	CAMPAIGN_API_ID VARCHAR(16777216),
	MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_ID VARCHAR(16777216),
	CANVAS_API_ID VARCHAR(16777216),
	CANVAS_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_STEP_API_ID VARCHAR(16777216),
	CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	GENDER VARCHAR(16777216),
	COUNTRY VARCHAR(16777216),
	TIMEZONE VARCHAR(16777216),
	LANGUAGE VARCHAR(16777216),
	EMAIL_ADDRESS VARCHAR(16777216),
	USER_AGENT VARCHAR(16777216),
	IP_POOL VARCHAR(16777216),
	MACHINE_OPEN VARCHAR(16777216),
	ESP VARCHAR(16777216),
	FROM_DOMAIN VARCHAR(16777216),
	IS_AMP BOOLEAN,
	SF_CREATED_AT TIMESTAMP_LTZ(9),
	-- Compound primary key for one-to-one relationships
	PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
);

-- create the table to hold our email click
CREATE OR REPLACE TABLE EMAIL_CLICKS (
    ID VARCHAR(16777216),
	USER_ID VARCHAR(16777216),
	EXTERNAL_USER_ID VARCHAR(16777216),
	DEVICE_ID VARCHAR(16777216),
	APP_GROUP_ID VARCHAR(16777216),
	APP_GROUP_API_ID VARCHAR(16777216),
	TIME TIMESTAMP_LTZ(9),
	DISPATCH_ID VARCHAR(16777216),
	SEND_ID VARCHAR(16777216),
	CAMPAIGN_ID VARCHAR(16777216),
	CAMPAIGN_API_ID VARCHAR(16777216),
	MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_ID VARCHAR(16777216),
	CANVAS_API_ID VARCHAR(16777216),
	CANVAS_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_STEP_API_ID VARCHAR(16777216),
	CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	GENDER VARCHAR(16777216),
	COUNTRY VARCHAR(16777216),
	TIMEZONE VARCHAR(16777216),
	LANGUAGE VARCHAR(16777216),
	EMAIL_ADDRESS VARCHAR(16777216),
    URL VARCHAR(16777216),
	USER_AGENT VARCHAR(16777216),
	IP_POOL VARCHAR(16777216),
    LINK_ID VARCHAR(16777216),
	LINK_ALIAS VARCHAR(16777216),
	MACHINE_OPEN VARCHAR(16777216),
	ESP VARCHAR(16777216),
	FROM_DOMAIN VARCHAR(16777216),
	IS_AMP BOOLEAN,
	SF_CREATED_AT TIMESTAMP_LTZ(9),
	-- Compound primary key for one-to-one relationships
	PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
);

-- create the table to hold our email unsubscribe data
CREATE OR REPLACE TABLE EMAIL_UNSUBSCRIBES (
    ID VARCHAR(16777216),
	USER_ID VARCHAR(16777216),
	EXTERNAL_USER_ID VARCHAR(16777216),
	DEVICE_ID VARCHAR(16777216),
	APP_GROUP_ID VARCHAR(16777216),
	APP_GROUP_API_ID VARCHAR(16777216),
	TIME TIMESTAMP_LTZ(9),
	DISPATCH_ID VARCHAR(16777216),
	SEND_ID VARCHAR(16777216),
	CAMPAIGN_ID VARCHAR(16777216),
	CAMPAIGN_API_ID VARCHAR(16777216),
	MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_ID VARCHAR(16777216),
	CANVAS_API_ID VARCHAR(16777216),
	CANVAS_VARIATION_API_ID VARCHAR(16777216),
	CANVAS_STEP_API_ID VARCHAR(16777216),
	CANVAS_STEP_MESSAGE_VARIATION_API_ID VARCHAR(16777216),
	GENDER VARCHAR(16777216),
	COUNTRY VARCHAR(16777216),
	TIMEZONE VARCHAR(16777216),
	LANGUAGE VARCHAR(16777216),
	EMAIL_ADDRESS VARCHAR(16777216),
	IP_POOL VARCHAR(16777216),
	SF_CREATED_AT TIMESTAMP_LTZ(9),
	-- Compound primary key for one-to-one relationships
	PRIMARY KEY (DISPATCH_ID, EXTERNAL_USER_ID)
);

-- ============================================
-- Synthetic base customers + Braze-like events
-- ============================================
-- This script creates a lighter-weight customer generator without windowed/web features
-- and synthesizes campaigns and Braze-style email events over the last 6 months.
--
-- Prereqs:
-- 1) Run braze_ddl.sql once to create CAMPAIGN_CHANGELOGS, EMAIL_SENDS, EMAIL_OPENS,
--    EMAIL_CLICKS, EMAIL_UNSUBSCRIBES tables.
-- 2) Execute this script.

-- ==================================================
-- UDTF: GENERATE_CUSTOMER_BASE (no windowed features)
-- ==================================================
CREATE OR REPLACE FUNCTION GENERATE_CUSTOMER_BASE(SEED INT)
RETURNS TABLE (
  -- Core demographics
  CUSTOMER_ID NUMBER,
  AGE NUMBER,
  CITY STRING,
  STATE STRING,
  INCOME NUMBER,
  SIGNUP_DATE DATE,

  -- Accounts and credit
  HAS_CHECKING BOOLEAN,
  HAS_SAVINGS BOOLEAN,
  HAS_CREDIT_CARD BOOLEAN,
  CREDIT_SCORE NUMBER,
  CHECKING_BALANCE FLOAT,
  SAVINGS_BALANCE FLOAT,
  CREDIT_BALANCE FLOAT,
  CREDIT_LIMIT FLOAT,

  -- Transaction history (aggregated)
  TXN_COUNT NUMBER,
  TXN_TOTAL_AMOUNT FLOAT,
  TXN_AVG_AMOUNT FLOAT,
  TXN_FREQ_PER_MONTH FLOAT,
  TXN_TREND_TRAVEL NUMBER,
  TXN_TREND_GROCERIES NUMBER,
  TXN_TREND_UTILITIES NUMBER,
  TXN_TREND_ENTERTAINMENT NUMBER,

  -- Segment and eligibility
  SEGMENT STRING,
  EMPLOYMENT_STATUS STRING,
  HOME_OWNERSHIP STRING,
  TENURE_MONTHS NUMBER,
  DTI FLOAT,
  NUM_CREDIT_CARDS NUMBER,
  ELIGIBLE_TRAVEL_CARD BOOLEAN,
  ELIGIBLE_CASHBACK_CARD BOOLEAN,
  ELIGIBLE_HIGH_YIELD_SAVINGS BOOLEAN,
  ELIGIBLE_AUTO_FINANCE BOOLEAN,
  ELIGIBLE_HOME_LOAN BOOLEAN,

  -- Additional FSI-interesting attributes
  LIFE_STAGE STRING,
  PREFERRED_CHANNEL STRING,
  MARKETING_OPT_IN BOOLEAN,
  CUSTOMER_VALUE_TIER STRING,
  RISK_SCORE NUMBER
)
LANGUAGE PYTHON
RUNTIME_VERSION = 3.11
PACKAGES = ('faker')
HANDLER = 'GenerateCustomerBase'
AS
$$
from faker import Faker
import random
from datetime import date

class GenerateCustomerBase:
    def __init__(self):
        self.faker = Faker('en_US')

    def _months_between(self, start_date: date, end_date: date) -> int:
        months = (end_date.year - start_date.year) * 12 + (end_date.month - start_date.month)
        return max(1, months)

    def _trend_score(self, previous: float, recent: float) -> int:
        # Map ratio to {-2,-1,0,1,2}
        if previous <= 0 and recent <= 0:
            return 0
        if previous <= 0:
            return 2
        ratio = recent / previous
        if ratio >= 1.5:
            return 2
        if ratio >= 1.15:
            return 1
        if ratio <= 0.67:
            return -2
        if ratio <= 0.85:
            return -1
        return 0

    def process(self, SEED: int):
        # Seed RNG for deterministic per-row generation
        random.seed(int(SEED))
        try:
            self.faker.seed_instance(int(SEED))
        except Exception:
            pass

        # Core demographics
        customer_id = random.randint(1, 10_000_000)
        age = random.randint(22, 75)
        city = self.faker.city()
        state = self.faker.state_abbr()
        income = random.randint(45000, 250000)
        signup_date = self.faker.date_between(start_date='-5y', end_date='today')
        months_active = self._months_between(signup_date, date.today())
        months = min(12, months_active)
        if months < 6:
            months = max(6, months)

        # Accounts and credit
        has_checking = random.random() < 0.85
        has_savings = random.random() < 0.80
        has_credit_card = random.random() < 0.70
        credit_score = random.randint(580, 850)

        if has_checking:
            checking_balance = round(random.uniform(0, income / 6.0), 2)
        else:
            checking_balance = 0.0

        if has_savings:
            savings_balance = round(random.uniform(income * 0.05, income * 0.60), 2)
        else:
            savings_balance = 0.0

        if has_credit_card:
            if credit_score < 630:
                base_low, base_high = 500, 1500
            elif credit_score < 690:
                base_low, base_high = 1000, 5000
            elif credit_score < 750:
                base_low, base_high = 3000, 15000
            else:
                base_low, base_high = 8000, 40000
            base_limit = random.uniform(base_low, base_high)
            scale_factor = max(0.5, min(1.5, income / 100000.0))
            credit_limit = min(50000.0, round(base_limit * scale_factor / 100.0) * 100.0)
            credit_limit = max(500.0, credit_limit)
            if credit_score < 630:
                util = random.uniform(0.50, 0.95)
            elif credit_score < 690:
                util = random.uniform(0.30, 0.80)
            elif credit_score < 750:
                util = random.uniform(0.15, 0.65)
            else:
                util = random.uniform(0.05, 0.50)
            credit_balance = round(min(credit_limit, credit_limit * util), 2)
        else:
            credit_limit = 0.0
            credit_balance = 0.0

        # Transaction history (simulate monthly spend per category and aggregate)
        categories = ['Travel', 'Groceries', 'Utilities', 'Entertainment']
        base_shares = {
            'Travel': random.uniform(0.01, 0.05),
            'Groceries': random.uniform(0.03, 0.08),
            'Utilities': random.uniform(0.01, 0.03),
            'Entertainment': random.uniform(0.005, 0.03),
        }
        monthly_spend = {c: [] for c in categories}
        for c in categories:
            slope = random.uniform(0.90, 1.10)
            level = income * base_shares[c] / 12.0
            for m in range(months):
                val = level * (slope ** m) * random.uniform(0.8, 1.2)
                monthly_spend[c].append(val)
        cat_totals = {c: sum(monthly_spend[c][-months:]) for c in categories}
        txn_total_amount = sum(cat_totals.values())
        txn_count = random.randint(5, 50)
        txn_avg_amount = round(txn_total_amount / txn_count, 2) if txn_count > 0 else 0.0
        txn_freq_per_month = round(txn_count / max(1, months_active), 3)

        half = max(3, months // 2)
        prev_window = max(3, half)
        recent_window = max(3, months - half)
        def sum_tail(vals, k):
            return sum(vals[-k:]) if k > 0 else 0.0
        def sum_prev(vals, k):
            return sum(vals[-(k*2):-k]) if k > 0 and len(vals) >= k*2 else sum(vals[:-k]) if k > 0 else 0.0
        trend_travel = self._trend_score(sum_prev(monthly_spend['Travel'], prev_window), sum_tail(monthly_spend['Travel'], recent_window))
        trend_groceries = self._trend_score(sum_prev(monthly_spend['Groceries'], prev_window), sum_tail(monthly_spend['Groceries'], recent_window))
        trend_utilities = self._trend_score(sum_prev(monthly_spend['Utilities'], prev_window), sum_tail(monthly_spend['Utilities'], recent_window))
        trend_entertainment = self._trend_score(sum_prev(monthly_spend['Entertainment'], prev_window), sum_tail(monthly_spend['Entertainment'], recent_window))

        # Segment derivation
        denom6 = txn_total_amount if txn_total_amount > 0 else 1.0
        pct_travel = (cat_totals['Travel'] / denom6)
        pct_groceries = (cat_totals['Groceries'] / denom6)
        pct_utilities = (cat_totals['Utilities'] / denom6)
        pct_entertainment = (cat_totals['Entertainment'] / denom6)
        if pct_travel > max(pct_groceries, pct_utilities, pct_entertainment):
            segment = 'Traveler'
        elif savings_balance > income * 0.3:
            segment = 'Saver'
        elif has_credit_card and credit_limit > 0 and (credit_balance / max(1.0, credit_limit)) > 0.6:
            segment = 'Revolver'
        else:
            segment = 'Everyday'

        # Employment and housing
        if age < 25:
            employment_status = random.choice(['Student', 'Employed'])
        elif age > 64:
            employment_status = random.choice(['Retired', 'Employed'])
        else:
            employment_status = random.choice(['Employed', 'Self-Employed'])
        home_ownership = random.choice(['Own', 'Rent', 'Family'])

        # Debt-to-income approximation
        mortgage_balance = random.uniform(0, income * 2.5) if home_ownership == 'Own' else 0.0
        auto_balance = random.uniform(0, 45000) if 22 <= age <= 60 else 0.0
        personal_loan_balance = random.uniform(0, 20000) if random.random() < 0.2 else 0.0
        monthly_debt_payment = (
            mortgage_balance * 0.004 +
            auto_balance * 0.02 +
            personal_loan_balance * 0.03 +
            credit_balance * 0.03
        )
        dti = round(min(0.99, monthly_debt_payment / max(1.0, income / 12.0)), 3)

        num_credit_cards = (random.randint(1, 4) if has_credit_card else 0)

        # Eligibility rules
        eligible_travel = (credit_score >= 680 and dti < 0.45)
        eligible_cashback = (credit_score >= 640 and dti < 0.5)
        eligible_hys = True
        eligible_auto = (credit_score >= 620 and dti < 0.5 and age >= 18)
        eligible_home = (credit_score >= 680 and dti < 0.43 and age >= 23)

        # Additional FSI attributes
        if age < 30:
            life_stage = 'Early Career'
        elif age < 45:
            life_stage = 'Mid Career'
        elif age < 65:
            life_stage = 'Established'
        else:
            life_stage = 'Retired'

        preferred_channel = random.choices(['email', 'mobile_push', 'sms'], weights=[0.6, 0.25, 0.15])[0]
        marketing_opt_in = (random.random() < (0.90 if preferred_channel == 'email' else 0.80))

        # Value tier by income and savings
        liquid = checking_balance + savings_balance
        if income >= 160000 or liquid >= 80000:
            customer_value_tier = 'High'
        elif income >= 90000 or liquid >= 30000:
            customer_value_tier = 'Medium'
        else:
            customer_value_tier = 'Low'

        # Risk score: higher with low credit score and high DTI
        base_risk = 100 - max(0, min(100, (credit_score - 550) / 3.0))
        dti_factor = min(60.0, dti * 100.0)
        risk_score = int(max(1, min(99, round(0.6 * base_risk + 0.4 * dti_factor + random.uniform(-5, 5)))))

        yield (
            # Core demographics
            customer_id,
            age,
            city,
            state,
            income,
            signup_date,

            # Accounts and credit
            has_checking,
            has_savings,
            has_credit_card,
            credit_score,
            float(checking_balance),
            float(savings_balance),
            float(credit_balance),
            float(credit_limit),

            # Transaction history (aggregated)
            int(txn_count),
            round(txn_total_amount, 2),
            float(txn_avg_amount),
            float(txn_freq_per_month),
            int(trend_travel),
            int(trend_groceries),
            int(trend_utilities),
            int(trend_entertainment),

            # Segment and eligibility
            segment,
            employment_status,
            home_ownership,
            int(months_active),
            float(dti),
            int(num_credit_cards),
            bool(eligible_travel),
            bool(eligible_cashback),
            bool(eligible_hys),
            bool(eligible_auto),
            bool(eligible_home),

            # Additional
            life_stage,
            preferred_channel,
            bool(marketing_opt_in),
            customer_value_tier,
            int(risk_score)
        )
$$;

-- ============================================
-- CUSTOMER_BASE (CTAS using UDTF via GENERATOR)
-- ============================================
CREATE OR REPLACE TABLE CUSTOMER_BASE AS
SELECT c.*
FROM TABLE(GENERATOR(ROWCOUNT => 1000000)) g,
     TABLE(GENERATE_CUSTOMER_BASE((SEQ4())::INT)) c;

-- Quick sanity peek
-- select * from CUSTOMER_BASE limit 20;

-- ============================================
-- Campaign synthesis (last ~6 months, 240 campaigns)
-- ============================================
CREATE OR REPLACE TEMP TABLE TMP_CAMPAIGNS AS
WITH base AS (
  SELECT
    SEQ4() AS seq,
    -- Spread start times over last 180 days
    DATEADD('day', -UNIFORM(0, 180, RANDOM()), CURRENT_TIMESTAMP()) AS start_ts,
    -- Campaign type rotation
    CASE MOD(SEQ4(), 6)
      WHEN 0 THEN 'TRAVEL_CARD'
      WHEN 1 THEN 'HIGH_YIELD_SAVINGS'
      WHEN 2 THEN 'CASHBACK_CARD'
      WHEN 3 THEN 'AUTO_LOAN'
      WHEN 4 THEN 'HOME_LOAN'
      ELSE 'CHECKING'
    END AS campaign_type,
    UNIFORM(800, 5000, RANDOM()) AS target_size
  FROM TABLE(GENERATOR(ROWCOUNT => 240))
), rates AS (
  SELECT
    campaign_type,
    -- Base performance rates by type
    CASE campaign_type
      WHEN 'TRAVEL_CARD' THEN 0.35
      WHEN 'HIGH_YIELD_SAVINGS' THEN 0.25
      WHEN 'CASHBACK_CARD' THEN 0.30
      WHEN 'AUTO_LOAN' THEN 0.22
      WHEN 'HOME_LOAN' THEN 0.18
      ELSE 0.28
    END AS open_rate,
    CASE campaign_type
      WHEN 'TRAVEL_CARD' THEN 0.050
      WHEN 'HIGH_YIELD_SAVINGS' THEN 0.030
      WHEN 'CASHBACK_CARD' THEN 0.040
      WHEN 'AUTO_LOAN' THEN 0.025
      WHEN 'HOME_LOAN' THEN 0.020
      ELSE 0.030
    END AS click_rate,
    CASE campaign_type
      WHEN 'TRAVEL_CARD' THEN 0.0015
      WHEN 'HIGH_YIELD_SAVINGS' THEN 0.0010
      WHEN 'CASHBACK_CARD' THEN 0.0012
      WHEN 'AUTO_LOAN' THEN 0.0008
      WHEN 'HOME_LOAN' THEN 0.0007
      ELSE 0.0009
    END AS unsub_rate
  FROM (
    SELECT DISTINCT campaign_type FROM base
  )
)
SELECT
  'CMP-' || LPAD(TO_VARCHAR(seq), 4, '0') AS id,
  UUID_STRING() AS api_id,
  start_ts,
  DATE_PART(EPOCH_SECOND, start_ts) AS time_epoch,
  campaign_type,
  'Email - ' || campaign_type || ' - ' || TO_CHAR(CONVERT_TIMEZONE('UTC', start_ts), 'YYYY-MM-DD') AS name,
  target_size,
  r.open_rate,
  r.click_rate,
  r.unsub_rate
FROM base b
JOIN rates r USING (campaign_type);

-- Insert campaign rows
INSERT INTO CAMPAIGN_CHANGELOGS (ID, TIME, APP_GROUP_ID, API_ID, NAME, CONVERSION_BEHAVIORS, ACTIONS)
SELECT
  id,
  time_epoch::NUMBER,
  'appgrp_1' AS app_group_id,
  api_id,
  name,
  ARRAY_CONSTRUCT('purchase', 'apply'),
  ARRAY_CONSTRUCT('email_send', 'email_open', 'email_click', 'email_unsubscribe')
from tmp_campaigns;

-- ============================================
-- Targeting + SENDS
-- ============================================
CREATE OR REPLACE TEMP TABLE TMP_RECIPIENTS AS
WITH eligible AS (
  SELECT
    c.api_id AS campaign_api_id,
    c.campaign_type,
    c.start_ts,
    c.target_size,
    cb.CUSTOMER_ID,
    cb.SEGMENT,
    cb.PREFERRED_CHANNEL,
    cb.MARKETING_OPT_IN,
    cb.ELIGIBLE_TRAVEL_CARD,
    cb.ELIGIBLE_CASHBACK_CARD,
    cb.ELIGIBLE_HIGH_YIELD_SAVINGS,
    cb.ELIGIBLE_AUTO_FINANCE,
    cb.ELIGIBLE_HOME_LOAN,
    cb.HAS_CHECKING,
    cb.AGE,
    CASE WHEN c.campaign_type = 'TRAVEL_CARD' THEN cb.ELIGIBLE_TRAVEL_CARD AND cb.SEGMENT IN ('Traveler','Everyday')
         WHEN c.campaign_type = 'HIGH_YIELD_SAVINGS' THEN cb.ELIGIBLE_HIGH_YIELD_SAVINGS AND cb.SEGMENT IN ('Saver','Everyday')
         WHEN c.campaign_type = 'CASHBACK_CARD' THEN cb.ELIGIBLE_CASHBACK_CARD AND cb.HAS_CREDIT_CARD
         WHEN c.campaign_type = 'AUTO_LOAN' THEN cb.ELIGIBLE_AUTO_FINANCE AND cb.AGE BETWEEN 22 AND 60
         WHEN c.campaign_type = 'HOME_LOAN' THEN cb.ELIGIBLE_HOME_LOAN AND cb.AGE > 25 AND cb.HOME_OWNERSHIP IN ('Rent','Family')
         WHEN c.campaign_type = 'CHECKING' THEN NOT cb.HAS_CHECKING
    END AS is_eligible
  FROM TMP_CAMPAIGNS c
  JOIN CUSTOMER_BASE cb ON 1=1
  WHERE cb.MARKETING_OPT_IN
), ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY campaign_api_id ORDER BY RANDOM()) AS rn
  FROM eligible
  WHERE is_eligible
)
SELECT campaign_api_id, campaign_type, start_ts, target_size, CUSTOMER_ID
FROM ranked
QUALIFY rn <= target_size;

-- Insert EMAIL_SENDS
INSERT INTO EMAIL_SENDS (
  ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME,
  DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID,
  CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, IP_POOL, MESSAGE_EXTRAS, ESP, FROM_DOMAIN, SF_CREATED_AT
)
SELECT
  UUID_STRING() AS ID,
  NULL AS USER_ID,
  r.CUSTOMER_ID::STRING AS EXTERNAL_USER_ID,
  NULL AS DEVICE_ID,
  'appgrp_1' AS APP_GROUP_ID,
  'appgrp_1' AS APP_GROUP_API_ID,
  DATEADD('minute', UNIFORM(0, 24*60, RANDOM()), c.start_ts) AS TIME,
  c.api_id AS DISPATCH_ID,
  UUID_STRING() AS SEND_ID,
  c.id AS CAMPAIGN_ID,
  c.api_id AS CAMPAIGN_API_ID,
  'var_' || LPAD(TO_VARCHAR(UNIFORM(1, 5, RANDOM())), 2, '0') AS MESSAGE_VARIATION_API_ID,
  NULL AS CANVAS_ID,
  NULL AS CANVAS_API_ID,
  NULL AS CANVAS_VARIATION_API_ID,
  NULL AS CANVAS_STEP_API_ID,
  NULL AS CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  NULL AS GENDER,
  'US' AS COUNTRY,
  'America/New_York' AS TIMEZONE,
  'en' AS LANGUAGE,
  'customer_' || r.CUSTOMER_ID || '@example.com' AS EMAIL_ADDRESS,
  'default' AS IP_POOL,
  NULL AS MESSAGE_EXTRAS,
  'SnowMail' AS ESP,
  'bank.example' AS FROM_DOMAIN,
  CURRENT_TIMESTAMP() AS SF_CREATED_AT
FROM TMP_RECIPIENTS r
JOIN TMP_CAMPAIGNS c ON c.api_id = r.campaign_api_id;

-- ============================================
-- EMAIL_OPENS (from sends, probabilistic)
-- ============================================
INSERT INTO EMAIL_OPENS (
  ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME,
  DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID,
  CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, USER_AGENT, IP_POOL, MACHINE_OPEN, ESP, FROM_DOMAIN, IS_AMP, SF_CREATED_AT
)
WITH joined AS (
  SELECT s.*, c.campaign_type, c.open_rate, b.PREFERRED_CHANNEL, b.SEGMENT
  FROM EMAIL_SENDS s
  JOIN TMP_CAMPAIGNS c ON c.api_id = s.CAMPAIGN_API_ID
  JOIN CUSTOMER_BASE b ON b.CUSTOMER_ID::STRING = s.EXTERNAL_USER_ID
), probs AS (
  SELECT *,
    LEAST(0.85,
      GREATEST(0.01,
        open_rate
        + CASE WHEN PREFERRED_CHANNEL = 'email' THEN 0.10 ELSE 0.00 END
        + CASE WHEN campaign_type = 'TRAVEL_CARD' AND SEGMENT = 'Traveler' THEN 0.08 ELSE 0.00 END
        + CASE WHEN campaign_type = 'HIGH_YIELD_SAVINGS' AND SEGMENT = 'Saver' THEN 0.06 ELSE 0.00 END
      )
    ) AS p_open
  FROM joined
)
SELECT
  UUID_STRING() AS ID,
  NULL AS USER_ID,
  EXTERNAL_USER_ID,
  NULL AS DEVICE_ID,
  APP_GROUP_ID,
  APP_GROUP_API_ID,
  DATEADD('minute', UNIFORM(5, 7*24*60, RANDOM()), TIME) AS TIME,
  DISPATCH_ID,
  SEND_ID,
  CAMPAIGN_ID,
  CAMPAIGN_API_ID,
  MESSAGE_VARIATION_API_ID,
  CANVAS_ID,
  CANVAS_API_ID,
  CANVAS_VARIATION_API_ID,
  CANVAS_STEP_API_ID,
  CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  NULL AS GENDER,
  COUNTRY,
  TIMEZONE,
  LANGUAGE,
  EMAIL_ADDRESS,
  'Mozilla/5.0' AS USER_AGENT,
  IP_POOL,
  NULL AS MACHINE_OPEN,
  ESP,
  FROM_DOMAIN,
  FALSE AS IS_AMP,
  CURRENT_TIMESTAMP() AS SF_CREATED_AT
FROM probs
WHERE UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) < p_open;

-- ============================================
-- EMAIL_CLICKS (conditioned on opens)
-- ============================================
INSERT INTO EMAIL_CLICKS (
  ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME,
  DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID,
  CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, URL, USER_AGENT, IP_POOL, LINK_ID, LINK_ALIAS, MACHINE_OPEN, ESP, FROM_DOMAIN, IS_AMP, SF_CREATED_AT
)
WITH joined AS (
  SELECT o.*, c.campaign_type, c.click_rate, b.SEGMENT
  FROM EMAIL_OPENS o
  JOIN TMP_CAMPAIGNS c ON c.api_id = o.CAMPAIGN_API_ID
  JOIN CUSTOMER_BASE b ON b.CUSTOMER_ID::STRING = o.EXTERNAL_USER_ID
), probs AS (
  SELECT *,
    LEAST(0.30,
      GREATEST(0.001,
        click_rate
        + CASE WHEN campaign_type = 'TRAVEL_CARD' AND SEGMENT = 'Traveler' THEN 0.02 ELSE 0.00 END
        + CASE WHEN campaign_type = 'HIGH_YIELD_SAVINGS' AND SEGMENT = 'Saver' THEN 0.015 ELSE 0.00 END
      )
    ) AS p_click
  FROM joined
)
SELECT
  UUID_STRING() AS ID,
  NULL AS USER_ID,
  EXTERNAL_USER_ID,
  NULL AS DEVICE_ID,
  APP_GROUP_ID,
  APP_GROUP_API_ID,
  DATEADD('minute', UNIFORM(1, 48*60, RANDOM()), TIME) AS TIME,
  DISPATCH_ID,
  SEND_ID,
  CAMPAIGN_ID,
  CAMPAIGN_API_ID,
  MESSAGE_VARIATION_API_ID,
  CANVAS_ID,
  CANVAS_API_ID,
  CANVAS_VARIATION_API_ID,
  CANVAS_STEP_API_ID,
  CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  NULL AS GENDER,
  COUNTRY,
  TIMEZONE,
  LANGUAGE,
  EMAIL_ADDRESS,
  'https://bank.example/offers' AS URL,
  'Mozilla/5.0' AS USER_AGENT,
  IP_POOL,
  UUID_STRING() AS LINK_ID,
  'primary_cta' AS LINK_ALIAS,
  NULL AS MACHINE_OPEN,
  ESP,
  FROM_DOMAIN,
  FALSE AS IS_AMP,
  CURRENT_TIMESTAMP() AS SF_CREATED_AT
FROM probs
WHERE UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) < p_click;

-- ============================================
-- EMAIL_UNSUBSCRIBES (low rates, more likely for misaligned segment)
-- ============================================
INSERT INTO EMAIL_UNSUBSCRIBES (
  ID, USER_ID, EXTERNAL_USER_ID, DEVICE_ID, APP_GROUP_ID, APP_GROUP_API_ID, TIME,
  DISPATCH_ID, SEND_ID, CAMPAIGN_ID, CAMPAIGN_API_ID, MESSAGE_VARIATION_API_ID,
  CANVAS_ID, CANVAS_API_ID, CANVAS_VARIATION_API_ID, CANVAS_STEP_API_ID, CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  GENDER, COUNTRY, TIMEZONE, LANGUAGE, EMAIL_ADDRESS, IP_POOL, SF_CREATED_AT
)
WITH joined AS (
  -- Base off of opens to ensure email was seen
  SELECT o.*, c.campaign_type, c.unsub_rate, b.PREFERRED_CHANNEL, b.SEGMENT
  FROM EMAIL_OPENS o
  JOIN TMP_CAMPAIGNS c ON c.api_id = o.CAMPAIGN_API_ID
  JOIN CUSTOMER_BASE b ON b.CUSTOMER_ID::STRING = o.EXTERNAL_USER_ID
), probs AS (
  SELECT *,
    LEAST(0.02,
      GREATEST(0.0001,
        unsub_rate
        + CASE WHEN PREFERRED_CHANNEL != 'email' THEN 0.0015 ELSE 0.0000 END
        + CASE WHEN campaign_type = 'AUTO_LOAN' AND SEGMENT = 'Saver' THEN 0.0005 ELSE 0.0000 END
      )
    ) AS p_unsub
  FROM joined
)
SELECT
  UUID_STRING() AS ID,
  NULL AS USER_ID,
  EXTERNAL_USER_ID,
  NULL AS DEVICE_ID,
  APP_GROUP_ID,
  APP_GROUP_API_ID,
  DATEADD('minute', UNIFORM(1, 5*24*60, RANDOM()), TIME) AS TIME,
  DISPATCH_ID,
  SEND_ID,
  CAMPAIGN_ID,
  CAMPAIGN_API_ID,
  MESSAGE_VARIATION_API_ID,
  CANVAS_ID,
  CANVAS_API_ID,
  CANVAS_VARIATION_API_ID,
  CANVAS_STEP_API_ID,
  CANVAS_STEP_MESSAGE_VARIATION_API_ID,
  NULL AS GENDER,
  COUNTRY,
  TIMEZONE,
  LANGUAGE,
  EMAIL_ADDRESS,
  IP_POOL,
  CURRENT_TIMESTAMP() AS SF_CREATED_AT
FROM probs
WHERE UNIFORM(0::FLOAT, 1::FLOAT, RANDOM()) < p_unsub;

-- Done.




