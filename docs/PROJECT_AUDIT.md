# VIKSHANA – Project Audit

## 1. Repository Overview
- **Source Repository**: `https://github.com/ajaiselvaraj/Vikshana-ZOHO.git`
- **Frontend**: `react-app/` (React 19, React Router v7, Axios, Recharts, Leaflet, Mermaid, `@xyflow/react`, `react-force-graph-2d`, `react-scripts` 5.0.1)
- **Backend**: `functions/vikshana_function/` (Node.js + Express 4.19, `zcatalyst-sdk-node`, `@google/genai`, `neo4j-driver`, `multer`, `pdf-parse`, `mammoth`, `csv-parse`)
- **ML Pipeline**: `ml_pipeline/` (Python FastAPI/ML models for Foresight crime forecasting, spatial clustering)

## 2. Zoho Catalyst Dependencies Identified
1. **Catalyst Configuration**:
   - `catalyst.json` (defines `vikshana_function` and `react-app` with `zcatalyst-cli-plugin-react`)
   - `catalyst-user-rules.json` (API Gateway rules)
   - `functions/vikshana_function/catalyst-config.json`
   - `catalystWebSDK.js` (root-level static SDK)
2. **Frontend Catalyst Usage**:
   - `react-app/package.json`: `zcatalyst-cli-plugin-react` dependency
   - `react-app/src/lib/catalyst.js`: dynamically loads `catalystWebSDK.js` and `/__catalyst/sdk/init.js`
   - `react-app/src/auth/Login.jsx`, `ConfirmPassword.jsx`: Catalyst auth hooks
   - `react-app/src/services/api.js`: Axios client configured for Catalyst function endpoints
3. **Backend Catalyst Usage**:
   - `functions/vikshana_function/package.json`: `zcatalyst-sdk-node`
   - `functions/vikshana_function/queries/datastoreClient.js`: Catalyst Data Store & ZCQL wrapper (with local fallback)
   - `functions/vikshana_function/services/AttachmentService.js`: Catalyst Stratus / File Store usage
   - `functions/vikshana_function/services/HealthService.js`, `DevController.js`, `CaseController.js`, `AuditService.js`, etc.

## 3. GLM / QuickML AI Dependencies Identified
- `functions/vikshana_function/services/glmClient.js`: Calls Zoho Catalyst QuickML GLM endpoint (`GLM_ENDPOINT`, `GLM_MODEL`, `GLM_API_KEY`, `CATALYST_ORG`, `CATALYST_TOKEN`).
- `functions/vikshana_function/services/glmStreamClient.js`: Streaming wrapper for GLM.
- `functions/vikshana_function/services/LLMService.js`, `CopilotService.js`, `QuickMLService.js`, `QuickMLRAGClient.js`: Orchestration services calling `glmClient`.
- `functions/vikshana_function/agents/*`: `EvidenceAgent.js`, `PlannerAgent.js`, `RelationshipAgent.js`, `ReportAgent.js`.

## 4. Database Tables (from `DATASTORE_SCHEMA.md`)
- Core tables: `UserMaster`, `AuditLog`, `AIInteractionLog`, `CaseMaster`, `CaseCategory`, `ArrestSurrender`, `Victim`
- Investigation Copilot tables: `Conversation`, `Message`, `InvestigationMemory`, `Attachment`, `Witness`, `Suspect`, `CCTVFootage`, `PhoneRecord`, `FinancialTransaction`
