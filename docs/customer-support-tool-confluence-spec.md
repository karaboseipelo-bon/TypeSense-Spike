# Customer Support Tool - Confluence PRD Breakdown + Basic Spec

## Document Control
- **Product**: Customer Support Tool
- **Prepared for**: Confluence publication
- **Source**: "Customer Support" product requirements draft
- **Version**: v1.0 (initial breakdown)

---

## 1) Executive Summary
Build a multi-level customer support platform that enables:
- **L1 (customer-facing agents)** to quickly log, triage, and resolve standard player issues.
- **L2 (specialists)** to handle technical/financial escalations with stronger controls.
- **Leads and management** to monitor SLA, staffing, quality, and ROI through role-based dashboards.

The platform is delivered in 3 phases:
1. Core ticketing, workflows, and visibility.
2. Omnichannel + automation.
3. AI-driven routing, assistance, and forecasting.

---

## 2) Problem Statement
Current support operations span multiple issue types and channels (phone/social/callbacks), but lack:
- Standardized ticket intake and mandatory data quality.
- Clear L1 -> L2 escalation controls and ownership.
- Real-time SLA enforcement.
- Unified operational and strategic dashboards.
- AI support for routing and draft responses.

This results in slower handling, duplicate work, and weak management visibility.

---

## 3) Goals & Non-Goals

### Goals
1. Reduce time-to-first-response and time-to-resolution.
2. Improve escalation quality and prevent double-handling.
3. Centralize omnichannel requests into one support workflow.
4. Introduce measurable SLA compliance and reporting.
5. Enable AI-assisted operations in later phases.

### Non-Goals (initially)
1. Replacing core payment gateways or game providers.
2. Full CRM replacement.
3. Fully autonomous AI resolution without human approval.

---

## 4) Users & Roles

### L1 Agent (Customer-Facing)
- Creates and updates tickets.
- Resolves standard issues.
- Escalates complex/financial/technical cases to L2.

### L2 Specialist (Technical/Financial)
- Claims escalated tickets.
- Performs reconciliation, overrides, and deeper investigations.
- Returns to L1 when customer follow-up is needed.

### L1 Lead
- Monitors queue load, staffing, first response speed, and sentiment risk.

### L2 Lead
- Monitors escalation bottlenecks, SLA adherence, quality, provider health, backlog.

### Management
- Monitors unit economics, channel mix, AI deflection, VIP churn risk, macro trends.

---

## 5) In-Scope Workflows

### L1 Primary Categories
- Payment queries (pending deposits/withdrawals, KYC upload help).
- Account access (password reset, OTP issues, self-exclusion/deactivation).
- Game/bonus issues (winnings crediting, tournament/bonus questions, lag/freezing).
- Outbound/social requests (callbacks, Telegram/WhatsApp/Facebook inquiries).

### L2 Escalation Categories
- Financial reconciliation (missing deposits, delayed withdrawals, winnings audits).
- Advanced technical support (manual password overrides, compliance-led permanent deletion, provider round-log investigations).
- Further escalation to Finance/Payments or Risk where required.

---

## 6) Functional Requirements (Basic Spec)

### FR-1 Ticket Creation & Standardization
- Mandatory fields: **phone number, category, description, image evidence**.
- System validates required fields before ticket submission.

### FR-2 Status Model
- Required statuses:
  - `Open`
  - `Pending-L1`
  - `Pending-L2`
  - `Resolved-L1`
  - `Resolved-L2`
- Recommended optional status:
  - `Reopened` (with reopen reason)

### FR-3 Priority Classification
- Priorities: `Critical`, `High`, `Medium`, `Low`.
- Priority visible in queue lists and dashboards.

### FR-4 Customer Context Panel
When opening a ticket, show:
- Player ID
- Deposit/withdrawal history
- VIP status
- Previous complaints
- Account flags

### FR-5 Escalation & Ownership
- L1 can resolve or escalate to L2.
- L2 **claim** action locks ownership to avoid duplicate handling.
- Reassignment allowed only to authorized roles.

### FR-6 Internal Notes & Auditability
- Internal notes visible only to staff.
- Audit trail captures all status, owner, and field changes with timestamp and actor.

### FR-7 SLA Monitoring
- Trigger visual alerts when:
  - No L1 touch within 15 minutes.
  - No L2 touch within 2 hours.

### FR-8 Omnichannel Intake (Phase 2)
- Social integrations ingest Telegram/Facebook messages as tickets.
- Website callback form auto-generates **high-priority** tickets.

### FR-9 VIP Routing (Phase 2)
- VIP customers auto-tagged and prioritized in assignment/routing.

### FR-10 Dashboards (Role-Based)
- L1 Lead: heat map, presence, first response time, leaderboard, anger/sentiment alerts.
- L2 Lead: escalation funnel, SLA compliance, ping-pong rate, provider health alerts, burn-down.
- Management: cost/ticket, channel mix, AI deflection, VIP risk, week-over-week trends.

### FR-11 AI Assistance (Phase 3)
- Draft response suggestions from FAQ + historical resolutions.
- Intelligent category prediction and L2 auto-routing for technical issues.

### FR-12 Predictive Analytics (Phase 3)
- Staffing demand forecast based on event/tournament schedules and historical volume.

---

## 7) Non-Functional Requirements (Basic Spec)
- **Availability**: 99.9% for core ticketing UI and APIs.
- **Performance**:
  - Ticket list query p95 < 2s.
  - Ticket update action p95 < 1s.
  - Dashboard refresh latency < 60s (near-real-time target).
- **Security**:
  - Role-based access control (RBAC).
  - Encryption in transit (TLS) and at rest.
  - Internal notes hidden from customer channels.
- **Compliance & Traceability**:
  - Immutable audit logs with actor and timestamp.
  - Controlled actions for account deletion/deactivation.
- **Scalability**:
  - Multi-agent concurrency for L1 and L2 queues.

---

## 8) Basic Technical Design

### 8.1 Suggested System Components
1. **Agent Web App**
   - Ticket queue, ticket detail, customer context panel, internal notes.
2. **Support API**
   - Ticket CRUD, escalation, claim, status transitions, SLA state.
3. **Workflow Engine**
   - Transition rules, ownership lock, SLA timers, reopen logic.
4. **Integration Connectors**
   - Telegram/Facebook inbound message ingestion.
   - Website callback webhook ingestion.
5. **Analytics & Reporting Service**
   - Aggregates operational events into dashboard metrics.
6. **AI Services (Phase 3)**
   - Classification model, response suggestion service, forecasting module.

### 8.2 Basic Data Model (Entities)
- `Customer` (customer_id, vip_tier, account_flags, contact_data)
- `Ticket` (ticket_id, customer_id, category, priority, status, channel, description, created_at)
- `TicketAttachment` (attachment_id, ticket_id, file_url, type, uploaded_at)
- `TicketAssignment` (ticket_id, assigned_role, assigned_user_id, claimed_at)
- `TicketComment` (comment_id, ticket_id, visibility_internal, author_id, body, created_at)
- `TicketAuditEvent` (event_id, ticket_id, actor_id, action, old_value, new_value, ts)
- `SlaEvent` (ticket_id, sla_type, breached_at, acknowledged_at)

### 8.3 Core API Endpoints (Illustrative)
- `POST /tickets` - create ticket with mandatory fields.
- `GET /tickets` - list/filter by status, priority, channel, owner.
- `GET /tickets/{id}` - full ticket + timeline + context.
- `POST /tickets/{id}/escalate` - L1 -> L2 escalation.
- `POST /tickets/{id}/claim` - L2 claim ownership.
- `POST /tickets/{id}/status` - transition status with validation.
- `POST /tickets/{id}/comments` - internal/public notes.
- `GET /dashboards/{role}` - role-based metrics payload.

### 8.4 Workflow Rules (Initial)
- Only allowed transitions (example):
  - `Open -> Pending-L1 | Pending-L2 | Resolved-L1`
  - `Pending-L1 -> Pending-L2 | Resolved-L1`
  - `Pending-L2 -> Resolved-L2 | Pending-L1`
  - `Resolved-* -> Reopened` (if enabled)
- `claim` permitted only for L2 tickets not already claimed.
- Financial categories default to `High` unless overridden by lead/supervisor.

---

## 9) Phased Delivery Plan

### Phase 1 - Core Infrastructure & Internal Logic
- Multi-agent support (L1/L2 concurrent seats).
- Ticket standardization and mandatory fields.
- Customer context panel.
- Priority + status model.
- Escalation, claim, internal notes, audit logs.
- Optional reopen support.

### Phase 2 - Omnichannel & Automation
- Telegram/Facebook ticket ingestion.
- Callback form auto-ticketing with high priority.
- VIP auto-tag and routing.
- Initial reporting suite.
- SLA visual alerts.

### Phase 3 - AI Optimization & Advanced Analytics
- AI draft response recommendations.
- AI ticket categorization and intelligent routing.
- Predictive staffing analytics.

---

## 10) KPI Framework / Success Metrics
- First Response Time (FRT) by channel and queue.
- Mean Time to Resolution (MTTR) by category.
- SLA breach rate (L1 15m, L2 2h).
- Escalation rate and L2 claim-to-resolution time.
- Ping-pong rate (L2 -> L1 return for missing info).
- AI deflection / AI-assist adoption.
- VIP repeat-issue rate (>3 issues in 7 days).

---

## 11) Risks & Mitigations
- **Risk**: Poor intake quality from L1.
  - **Mitigation**: Mandatory fields + validation + training + ping-pong monitoring.
- **Risk**: Channel integration instability.
  - **Mitigation**: Retry queues, dead-letter handling, connector observability.
- **Risk**: Over-escalation to L2.
  - **Mitigation**: Better category guidance, L1 playbooks, QA reviews.
- **Risk**: AI misclassification (Phase 3).
  - **Mitigation**: Human-in-the-loop approval and confidence thresholds.

---

## 12) Open Questions
1. Should WhatsApp be native in Phase 2, or only listed for manual handling initially?
2. What is the source of truth for VIP status and account flags?
3. Which actions require dual-authorization (e.g., permanent account deletion)?
4. Are customer-visible replies sent from this platform or from channel-native tools?
5. What are retention requirements for attachments and audit logs?

---

## 13) Acceptance Criteria (v1 / Phase 1)
1. L1 can create tickets only when mandatory fields are complete.
2. L1 can resolve or escalate tickets; L2 can claim escalations.
3. Status transitions enforce role-based rules.
4. Internal notes are staff-only and never customer-visible.
5. Audit log records all key ticket lifecycle actions.
6. Customer context panel displays required account attributes.
7. Dashboards show at least baseline operational metrics.

---

## 14) Confluence Publishing Notes
- Suggested Confluence page title:
  - **Customer Support Tool - Product Requirements Breakdown & Basic Technical Spec**
- Suggested labels:
  - `customer-support`, `ticketing`, `operations`, `support-workflow`, `spec`
- Suggested child pages (future):
  - API Contract
  - Data Dictionary
  - SLA Policy
  - AI Guardrails
