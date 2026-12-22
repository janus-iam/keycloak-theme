/**
 * This file has been claimed for ownership from @oussemasahbeni/keycloakify-login-shadcn version 250005.0.0.
 * To relinquish ownership and restore this file to its original content, run the following command:
 * 
 * $ npx keycloakify own --path "components/ui/spinner.tsx" --revert
 */

import { Loader2Icon } from "lucide-react";

import { cn } from "#/lib/utils";

function Spinner({ className, ...props }: React.ComponentProps<"svg">) {
    return (
        <Loader2Icon
            data-slot="spinner"
            role="status"
            aria-label="Loading"
            className={cn("size-4 animate-spin", className)}
            {...props}
        />
    );
}

export { Spinner };
