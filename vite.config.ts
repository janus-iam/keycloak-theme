import tailwindcss from "@tailwindcss/vite";
import react from "@vitejs/plugin-react";
import { keycloakify } from "keycloakify/vite-plugin";
import { defineConfig } from "vite";

import { kcEnvironmentVariables } from "./src/kc-env.ts";

// https://vite.dev/config/
export default defineConfig({
    plugins: [
        react(),
        tailwindcss(),
        keycloakify({
            accountThemeImplementation: "none",
            themeName: "janus",
            keycloakVersionTargets: {
                "22-to-25": false,
                "all-other-versions": "janus.jar",
            },
            environmentVariables: kcEnvironmentVariables,
        }),
    ],
});
