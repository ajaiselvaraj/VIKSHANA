# VIKSHANA – Old Architecture

## System Topology (Zoho Catalyst)
```
[React 19 SPA (react-app)]
   │  (catalystWebSDK.js / __catalyst/sdk/init.js)
   ▼
[Zoho Catalyst API Gateway (catalyst-user-rules.json)]
   │
   ├──► [Catalyst Auth] (UserMaster + Catalyst Web SDK)
   ├──► [Catalyst Advanced I/O Function: vikshana_function (Express.js)]
   │       ├──► [Catalyst Data Store / ZCQL] (datastoreClient.js)
   │       ├──► [Catalyst File Store / Stratus] (AttachmentService.js)
   │       └──► [Catalyst QuickML GLM] (glmClient.js / glmStreamClient.js)
   └──► [ML Pipeline (Python)] (ml_pipeline/)
```

## Key Limitations of Old Architecture
1. **Vendor Lock-in**: Tightly coupled to `zcatalyst-sdk-node`, `zcatalyst-cli-plugin-react`, and Catalyst Data Store (no enforced foreign keys, no SQL migrations, no Row Level Security).
2. **AI Lock-in**: Relies on Zoho Catalyst QuickML GLM (`GLM_ENDPOINT`, `CATALYST_TOKEN`) with hardcoded/mocked fallbacks.
3. **Local Development Friction**: Requires Catalyst CLI or local fallback datastore workarounds (`server.js`).
