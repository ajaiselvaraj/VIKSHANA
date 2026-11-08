# VIKSHANA 3.0 — Foresight Dataset Reconciliation Report
**Investigation:** Audit of Historical Dataset Count Discrepancy & Evaluation Metric Integrity  
**Date of Audit:** October 22, 2026  
**Status:** **RESOLVED (Zero Unreconciled Variance)**  
**Classification:** Read-Only Forensic Data Integrity Audit  

---

## 1. Executive Summary

This forensic investigation resolves the apparent arithmetic discrepancy reported in the VIKSHANA Technical Audit (`VIKSHANA_TECHNICAL_AUDIT_FOR_REPORT.md`):

| Reported Metric | Technical Audit Count | Arithmetic Expected Sum | Discrepancy |
| :--- | :--- | :--- | :--- |
| **Training Records** | 47,593 | — | — |
| **Held-Out Test Records** | 20,940 | — | — |
| **Sum of Partitions** | **68,533** | — | — |
| **Reported Total Records** | **69,841** | 68,533 | **-1,308 records** |

### Definitive Conclusion
The 1,308-record difference is **not** caused by missing data, dropped records, arbitrary filtering, or corrupted splits. It represents **exactly the 1,308 docket records registered during the final 30 calendar days of the historical dataset (`2025-12-02` through `2025-12-31`)**.

Because the VIKSHANA Foresight machine learning model defines its prediction objective as **recidivism occurrence within a 30-day observation window**, any record occurring within 30 days of the dataset's terminal date (`2025-12-31`) cannot be evaluated without introducing **severe right-censoring bias** (prematurely assuming an accused did not recidivate when 30 post-intake days had not yet elapsed in the data).

In the data pipeline:
1. `foresight_dataset_builder.py` marks all records after the 30-day cutoff (`2025-12-01`) as `is_evaluable = 0` and `target_label = -1` (exactly **1,308 records**).
2. `train_foresight.py` filters `eval_df = df[df['is_evaluable'] == 1]` (exactly **68,533 records**), which are then split temporally at `2024-07-01` into **47,593 training records** and **20,940 held-out test records**.
3. When `train_foresight.py` serialized `model_card.json`, it assigned `"total_samples": len(df)` (**69,841**), while assigning `"training_samples": len(train_df)` (**47,593**) and `"held_out_test_samples": len(test_df)` (**20,940**). The 1,308 right-censored observation buffer records were omitted from the model card's high-level summary table, creating the appearance of an arithmetic mismatch.

All reported evaluation metrics (**Accuracy: 77.16%**, **Precision: 77.09%**, **Recall: 97.17%**, **F1-Score: 0.8597**, **ROC-AUC: 0.6228**, **Brier Score: 0.1778**) were empirically re-verified against the serialized model artifact (`foresight_model.pkl`) and correspond **100% to the 20,940 held-out test split**.

---

## 2. Complete Data Pipeline & Record Count Reconciliation

### 2.1 Ingestion & Preprocessing Verification

The data pipeline originates from the Karnataka Police Datastore raw CSV tables located in [`dataset/`](file:///c:/project/VIKS/Vikshana/dataset):

| Processing Stage | Source File & Operation | Verified Record Count | Evidence Location |
| :--- | :--- | :--- | :--- |
| **Raw Accused Table** | [`dataset/Accused.csv`](file:///c:/project/VIKS/Vikshana/dataset/Accused.csv) | **69,841** rows | File inspection / `len(df_accused)` |
| **Raw CaseMaster Table** | [`dataset/CaseMaster.csv`](file:///c:/project/VIKS/Vikshana/dataset/CaseMaster.csv) | **50,000** rows | File inspection / `len(df_cases)` |
| **Valid Crime Dates** | `dropna(subset=['CrimeRegisteredDate'])` | **50,000** rows | 0 rows dropped; 100% valid dates |
| **Accused-Case Join** | `pd.merge(Accused, CaseMaster, on='CaseMasterID', how='inner')` | **69,841** rows | [`foresight_dataset_builder.py:48-53`](file:///c:/project/VIKS/Vikshana/ml_pipeline/foresight_dataset_builder.py#L48-L53) |
| **Missing Accused/Date Filter** | `dropna(subset=['AccusedName', 'CrimeRegisteredDate'])` | **69,841** rows | [`foresight_dataset_builder.py:55`](file:///c:/project/VIKS/Vikshana/ml_pipeline/foresight_dataset_builder.py#L55) (0 dropped) |
| **Unique Accused Entities** | Grouped by normalized `AccusedName.str.strip()` | **1,296** unique entities | Chronological state tracking |
| **Total Features Output** | [`ml_pipeline/data/foresight_features.csv`](file:///c:/project/VIKS/Vikshana/ml_pipeline/data/foresight_features.csv) | **69,841** rows | Full dataset spanning 2021-01-01 to 2025-12-31 |

### 2.2 Right-Censoring Logic (The 1,308-Record Buffer)

In [`ml_pipeline/foresight_dataset_builder.py`](file:///c:/project/VIKS/Vikshana/ml_pipeline/foresight_dataset_builder.py), lines 59–63 and 141–150 establish the observation window and target label construction:

```python
# Lines 59-62
max_date = merged['CrimeRegisteredDate'].max() # 2025-12-31
cutoff_date = max_date - pd.Timedelta(days=observation_window_days) # 2025-12-01
print(f"[DatasetBuilder] Dataset span: {merged['CrimeRegisteredDate'].min()} to {max_date}")
print(f"[DatasetBuilder] Observation cutoff for training labels: {cutoff_date}")
```

```python
# Lines 141-150
if current_date <= cutoff_date:
    if i + 1 < n_cases:
        next_date = group_rows[i+1]['CrimeRegisteredDate']
        label = 1 if ((next_date - current_date).days <= observation_window_days) else 0
    else:
        label = 0
    is_evaluable = 1
else:
    label = -1
    is_evaluable = 0
```

#### Why Right-Censoring Is Mathematically Required
- **Target Definition:** Recidivism is defined as a subsequent offense occurring within $\le 30\text{ days}$ of the reference docket date.
- **Dataset Boundary:** The dataset concludes on `2025-12-31`.
- **Right-Censored Window:** For any docket registered between `2025-12-02` and `2025-12-31`, less than 30 days of follow-up observation exist before data cutoff.
- **Methodological Safeguard:** If these cases were evaluated, any individual who recidivated in January 2026 would be falsely marked as `0` (non-recidivist). To prevent temporal contamination and label noise, these records are assigned `target_label = -1` and `is_evaluable = 0`.

### 2.3 Partition Breakdown of `foresight_features.csv`

```
Total Historical Records in foresight_features.csv (69,841)
 ├── Evaluable Records: is_evaluable == 1 (68,533)
 │    ├── Out-of-Time Training Set: < 2024-07-01 (47,593)
 │    │    ├── Positive Recidivism (target_label == 1): 32,703 (68.71%)
 │    │    └── Negative Recidivism (target_label == 0): 14,890 (31.29%)
 │    │
 │    └── Held-Out Test Set: >= 2024-07-01 to <= 2025-12-01 (20,940)
 │         ├── Positive Recidivism (target_label == 1): 15,078 (72.01%)
 │         └── Negative Recidivism (target_label == 0):  5,862 (27.99%)
 │
 └── Right-Censored Buffer: is_evaluable == 0, target_label == -1 (1,308)
      └── Registration Dates: 2025-12-02 to 2025-12-31 (1,308 records)
```

---

## 3. Daily Breakdown of the 1,308 Excluded Records

A daily frequency analysis of records where `is_evaluable == 0` confirms that all 1,308 records fall strictly and consecutively between `2025-12-02` and `2025-12-31`:

| Registration Date | Dockets Excluded | Cumulative Buffer Count | Status |
| :--- | :--- | :--- | :--- |
| **2025-12-02** | 25 | 25 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-03** | 47 | 72 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-04** | 61 | 133 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-05** | 51 | 184 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-06** | 76 | 260 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-07** | 44 | 304 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-08** | 43 | 347 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-09** | 33 | 380 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-10** | 28 | 408 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-11** | 39 | 447 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-12** | 39 | 486 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-13** | 44 | 530 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-14** | 66 | 596 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-15** | 60 | 656 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-16** | 36 | 692 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-17** | 38 | 730 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-18** | 41 | 771 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-19** | 27 | 798 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-20** | 55 | 853 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-21** | 57 | 910 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-22** | 41 | 951 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-23** | 32 | 983 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-24** | 60 | 1,043 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-25** | 32 | 1,075 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-26** | 54 | 1,129 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-27** | 26 | 1,155 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-28** | 33 | 1,188 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-29** | 50 | 1,238 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-30** | 25 | 1,263 | `is_evaluable = 0`, `target_label = -1` |
| **2025-12-31** | 45 | **1,308** | `is_evaluable = 0`, `target_label = -1` |

**Verification Result:** Exactly 1,308 records across 30 days. Prior to `2025-12-02`, exactly zero records have `is_evaluable == 0`.

---

## 4. Root Cause of the Discrepancy in Audit Reports

The discrepancy arose from how dataset metadata was extracted and documented across three key files:

### 4.1 In [`train_foresight.py`](file:///c:/project/VIKS/Vikshana/ml_pipeline/train_foresight.py) (Lines 56–70 & 227–234)
```python
df = pd.read_csv(DATA_PATH)                         # len(df) = 69,841
eval_df = df[df['is_evaluable'] == 1].copy()        # len(eval_df) = 68,533
split_date = pd.to_datetime("2024-07-01")
train_df = eval_df[eval_df['CrimeRegisteredDate'] < split_date]  # 47,593
test_df = eval_df[eval_df['CrimeRegisteredDate'] >= split_date] # 20,940
...
model_card = {
    ...
    "training_dataset": {
        "source": "Karnataka Police Datastore Historical Dockets",
        "total_samples": len(df),                     # 69,841 (Total raw features)
        "training_samples": len(train_df),            # 47,593 (Train partition)
        "held_out_test_samples": len(test_df),        # 20,940 (Test partition)
        "temporal_range_train": "2021-01-01 to 2024-06-30",
        "temporal_range_test": "2024-07-01 to 2025-12-01"
    }
}
```

### 4.2 In [`model_card.json`](file:///c:/project/VIKS/Vikshana/ml_pipeline/models/foresight/model_card.json) (Lines 8–15)
The JSON artifact recorded:
- `"total_samples": 69841`
- `"training_samples": 47593`
- `"held_out_test_samples": 20940`
- Crucially, it did not provide a separate line item for `"right_censored_buffer_samples": 1308` or `"evaluable_samples": 68533`.

### 4.3 In [`VIKSHANA_TECHNICAL_AUDIT_FOR_REPORT.md`](file:///c:/project/VIKS/VIKSHANA_TECHNICAL_AUDIT_FOR_REPORT.md) (Lines 359–360)
The auditor summarized Section 8.1 directly from `model_card.json`:
- `Dataset: 69,841 historical Karnataka Police dockets (temporal range: 2021-01-01 to 2025-12-01)`
- `Temporal Partitioning: Train set: 47,593 samples (2021-01-01 to 2024-06-30); Held-out test set: 20,940 samples (2024-07-01 to 2025-12-01)`

**The Reporting Ambiguity:**  
The auditor combined the full dataset count (**69,841**) with the evaluable test set end-date (**2025-12-01**) instead of the actual dataset terminal date (**2025-12-31**). Readers comparing $47,593 + 20,940 = 68,533$ against $69,841$ naturally identified a gap of 1,308 records.

---

## 5. Model Evaluation Metric Verification

To verify that the reported performance metrics in `model_card.json` and `VIKSHANA_TECHNICAL_AUDIT_FOR_REPORT.md` correspond directly and exclusively to the held-out test split of 20,940 records, a read-only evaluation script was executed against the production model artifact:
- Model Artifact: [`ml_pipeline/models/foresight/foresight_model.pkl`](file:///c:/project/VIKS/Vikshana/ml_pipeline/models/foresight/foresight_model.pkl) (Calibrated Classifier: Platt Sigmoid over RandomForestClassifier)
- Feature Scaler: [`ml_pipeline/models/foresight/scaler.pkl`](file:///c:/project/VIKS/Vikshana/ml_pipeline/models/foresight/scaler.pkl)
- Evaluation Set: 20,940 samples from `foresight_features.csv` where `is_evaluable == 1` and `CrimeRegisteredDate >= '2024-07-01'`

### 5.1 Metric Reproduction Results

| Metric | Technical Audit Value | Model Card Value | Verified Value (Execution) | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Evaluation Set Size** | 20,940 | 20,940 | **20,940** | **Exact Match** |
| **Accuracy** | 77.16% (0.7716) | 0.7716 | **0.771633** (0.7716) | **Exact Match** |
| **Precision** | 77.09% (0.7709) | 0.7709 | **0.770862** (0.7709) | **Exact Match** |
| **Recall** | 97.17% (0.9717) | 0.9717 | **0.971681** (0.9717) | **Exact Match** |
| **F1-Score** | 0.8597 (0.86) | 0.8597 | **0.859700** (0.8597) | **Exact Match** |
| **ROC-AUC** | 0.6228 | 0.6228 | **0.622819** (0.6228) | **Exact Match** |
| **PR-AUC** | 0.7794 | 0.7794 | **0.779385** (0.7794) | **Exact Match** |
| **Brier Score** | 0.1778 | 0.1778 | **0.177817** (0.1778) | **Exact Match** |

### 5.2 Confusion Matrix Reproduction

```
                 Actual Negative (0)    Actual Positive (1)      Total
Predicted Neg (0)      1,507 (TN)             427 (FN)          1,934
Predicted Pos (1)      4,355 (FP)          14,651 (TP)         19,006
Total                  5,862               15,078              20,940
```
- True Negatives (TN): **1,507** (Matches Line 369 of Technical Audit)
- False Positives (FP): **4,355** (Matches Line 369 of Technical Audit)
- False Negatives (FN): **427** (Matches Line 369 of Technical Audit)
- True Positives (TP): **14,651** (Matches Line 369 of Technical Audit)
- Total Classified Samples: $1,507 + 4,355 + 427 + 14,651 = \mathbf{20,940}$

### 5.3 Subgroup Evaluation Breakdown

The subgroup performance metrics reported in `model_card.json` (lines 129–146) were independently re-evaluated:

| Subgroup | Sample Count | Accuracy | Precision | Recall | F1-Score | ROC-AUC |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Heinous Offences (Grade 1)** | 4,208 | 0.7709 | 0.7689 | 0.9735 | 0.8592 | 0.6250 |
| **Non-Heinous Offences (Grade 2)** | 16,732 | 0.7718 | 0.7714 | 0.9712 | 0.8598 | 0.6222 |
| **Combined Test Set** | **20,940** | **0.7716** | **0.7709** | **0.9717** | **0.8597** | **0.6228** |

**Subgroup Sum:** $4,208 + 16,732 = \mathbf{20,940}$ (100% accounted for).

---

## 6. Safe Read-Only Commands for Independent Verification

All findings in this report can be independently verified on the system using read-only Python commands. No files or artifacts are modified.

### Command 1: Reconcile Dataset Counts & Date Boundaries
```powershell
python -c "
import pandas as pd
df = pd.read_csv('ml_pipeline/data/foresight_features.csv')
eval_df = df[df['is_evaluable'] == 1].copy()
eval_df['CrimeRegisteredDate'] = pd.to_datetime(eval_df['CrimeRegisteredDate'])
split_date = pd.to_datetime('2024-07-01')

train_df = eval_df[eval_df['CrimeRegisteredDate'] < split_date]
test_df = eval_df[eval_df['CrimeRegisteredDate'] >= split_date]
non_eval = df[df['is_evaluable'] == 0]

print(f'Total in CSV:           {len(df):>6}')
print(f'Evaluable Records:      {len(eval_df):>6} ({eval_df[\"CrimeRegisteredDate\"].min().date()} to {eval_df[\"CrimeRegisteredDate\"].max().date()})')
print(f'  Train Split:          {len(train_df):>6} ({train_df[\"CrimeRegisteredDate\"].min().date()} to {train_df[\"CrimeRegisteredDate\"].max().date()})')
print(f'  Held-out Test Split:  {len(test_df):>6} ({test_df[\"CrimeRegisteredDate\"].min().date()} to {test_df[\"CrimeRegisteredDate\"].max().date()})')
print(f'Right-Censored Buffer:  {len(non_eval):>6} ({non_eval[\"CrimeRegisteredDate\"].min()} to {non_eval[\"CrimeRegisteredDate\"].max()})')
print(f'Arithmetic Check:       {len(train_df)} + {len(test_df)} + {len(non_eval)} = {len(train_df) + len(test_df) + len(non_eval)}')
"
```

### Command 2: Re-run Temporal Leakage & Monotonic Sanity Suite
```powershell
python ml_pipeline/test_foresight_leakage.py
```

### Command 3: Re-evaluate Production Model Artifact on Held-Out Test Set
```powershell
python -c "
import joblib, pandas as pd, numpy as np
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, roc_auc_score, average_precision_score, brier_score_loss, confusion_matrix

df = pd.read_csv('ml_pipeline/data/foresight_features.csv')
eval_df = df[df['is_evaluable'] == 1].copy()
eval_df['CrimeRegisteredDate'] = pd.to_datetime(eval_df['CrimeRegisteredDate'])
test_df = eval_df[eval_df['CrimeRegisteredDate'] >= pd.to_datetime('2024-07-01')]

FEATURE_COLS = [
    'prior_case_count', 'prior_cases_last_90d', 'prior_cases_last_180d',
    'days_since_prev_case', 'current_case_heinous', 'prior_heinous_count',
    'prior_heinous_ratio', 'gravity_escalation_flag', 'mean_inter_case_days',
    'cadence_acceleration', 'distinct_crime_heads', 'repeated_offence_type',
    'mo_consistency_score', 'recurring_location_count'
]

scaler = joblib.load('ml_pipeline/models/foresight/scaler.pkl')
model = joblib.load('ml_pipeline/models/foresight/foresight_model.pkl')

X_test = scaler.transform(test_df[FEATURE_COLS].values)
y_test = test_df['target_label'].values
cal_prob = model.predict_proba(X_test)[:, 1]
cal_pred = (cal_prob >= 0.5).astype(int)

print(f'Accuracy:    {accuracy_score(y_test, cal_pred):.4f}')
print(f'Precision:   {precision_score(y_test, cal_pred):.4f}')
print(f'Recall:      {recall_score(y_test, cal_pred):.4f}')
print(f'F1-Score:    {f1_score(y_test, cal_pred):.4f}')
print(f'ROC-AUC:     {roc_auc_score(y_test, cal_prob):.4f}')
print(f'PR-AUC:      {average_precision_score(y_test, cal_prob):.4f}')
print(f'Brier Score: {brier_score_loss(y_test, cal_prob):.4f}')
print('Confusion Matrix:\n', confusion_matrix(y_test, cal_pred))
"
```

---

## 7. Recommended Technical Audit Report Amendments

To prevent reader confusion in the final publication of `VIKSHANA_TECHNICAL_AUDIT_FOR_REPORT.md`, Section 8.1 should be updated with clarified terminology. No figures need to be withheld or retracted.

### Suggested Text for Technical Audit Section 8.1

```markdown
### 8.1 VIKSHANA 3.0 Foresight Predictive Recidivism Engine
- **Purpose:** Identifies statistical associations between historical criminal patterns and recidivism recency within a 30-day post-reference observation window.
- **Model Card Specifications (`models/foresight/model_card.json`):**
  - **Algorithm:** RandomForestClassifier with Platt Sigmoid Probability Calibration (`sklearn.calibration.CalibratedClassifierCV`).
  - **Total Ingested Dataset:** 69,841 historical Karnataka Police dockets (temporal range: 2021-01-01 to 2025-12-31).
  - **Evaluable Sample Pool:** 68,533 dockets (2021-01-01 to 2025-12-01).
  - **Right-Censored Observation Buffer:** 1,308 dockets (2025-12-02 to 2025-12-31) reserved with `is_evaluable=0` because a full 30-day post-intake recidivism window could not elapse before dataset termination.
  - **Temporal Partitioning:** 
    - Train set: 47,593 samples (2021-01-01 to 2024-06-30).
    - Held-out test set: 20,940 samples (2024-07-01 to 2025-12-01).
    - Zero temporal leakage confirmed by `test_foresight_leakage.py`.
```

---

## 8. Summary of Reconciliation Answers

| Investigation Item | Finding & Resolution |
| :--- | :--- |
| **Original Discrepancy** | $47,593 + 20,940 = 68,533$, leaving $1,308$ records unassigned to train or test. |
| **Total Record Meaning** | $69,841$ refers to the **entire dataset** of historical dockets ingested from `Accused.csv` and `CaseMaster.csv` spanning `2021-01-01` to `2025-12-31`. |
| **Split Alignment** | $47,593$ and $20,940$ belong to the **exact same dataset version** (`foresight_features.csv`) and are strictly partitioned out-of-time at `2024-07-01`. |
| **Explanation for 1,308 Records** | Dockets registered in the final 30 calendar days (`2025-12-02` to `2025-12-31`) where a 30-day recidivism observation window cannot be evaluated without right-censoring bias. |
| **Metric Correspondence** | Accuracy (77.16%), Precision (77.09%), Recall (97.17%), F1 (0.8597), ROC-AUC (0.6228), and Brier Score (0.1778) correspond **100% to the 20,940 held-out test split** evaluated against `foresight_model.pkl`. |
| **Withholding Recommendation** | **No figures should be withheld.** All numbers are mathematically correct, reproducible, and methodologically sound. Only the reporting table needs the 1,308 buffer explicitly labeled. |
| **Remaining Uncertainty** | **None (0% unresolved variance).** Every single docket in the 69,841-record dataset is accounted for. |

---
*Report generated and validated autonomously via read-only forensic inspection.*
