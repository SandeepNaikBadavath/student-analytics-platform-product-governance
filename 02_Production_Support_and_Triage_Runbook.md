# Production Support & Incident Triage Runbook

## 1. Incident Severity Classification & SLA Matrix

| Severity Level | Definition / Impact | Target Response SLA | Target Resolution SLA | Escalation Owner |
|---|---|---|---|---|
| **Sev-1 (Critical)** | Entire LMS sync down; fee gateway transactions blocked for all students | < 15 mins | < 2 hours | Lead Engineer & Product Lead |
| **Sev-2 (High)** | Batch data discrepancy affecting grades/transcripts for an entire department | < 30 mins | < 4 hours | Senior Product Analyst |
| **Sev-3 (Medium)** | Individual student enrollment status or dashboard report refresh lag | < 2 hours | < 24 hours | Operations / Product Support |
| **Sev-4 (Low)** | Minor UI/UX label discrepancy or non-critical formatting issue in Power BI | < 8 hours | < 72 hours | Assigned Scrum Dev |

## 2. Root Cause Analysis (RCA) Framework
For every Sev-1/Sev-2 incident, a formal RCA is published within Confluence covering:
1. Incident Timeline & Detection Mechanism
2. Root Cause (Data Schema Drift, API Timeout, Locking contention, Unhandled Nulls)
3. SQL Diagnostic Scripts & Corrective Action Taken
4. Preventative Measures (New automated unit tests or validation triggers)
