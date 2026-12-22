/* Owned wrapper. Login pages keep importing #/components/ui/* so upstream
 * page files can stay unowned. This file re-exports the Janus primitive.
 */

export { Tooltip, TooltipTrigger, TooltipContent, TooltipProvider } from "@janus-iam/ui/components/tooltip";
