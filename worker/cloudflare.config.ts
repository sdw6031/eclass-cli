import { bindings, defineConfig } from "cf/config";

/**
 * Secret-like files were detected but not read or migrated: .dev.vars.example. Only `secrets.required` entries are migrated.
 * @see https://developers.cloudflare.com/workers/configuration/secrets/
 */

export default defineConfig({
	worker: {
		name: "eclass-mcp",
		workersDev: true,
		previewUrls: false,
		compatibilityDate: "2026-09-01",
		compatibilityFlags: [
			"nodejs_compat",
		],
		entrypoint: "src/index.ts",
		env: {
			// Preserve the existing namespace in the deploying account.
			SESSION: bindings.kv({ id: "7177c552edda4b0b96cad82a3c0d3c76" }),
		},
	},
});
