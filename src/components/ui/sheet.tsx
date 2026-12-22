/* Owned wrapper. Login pages keep importing #/components/ui/* so upstream
 * page files can stay unowned. This file re-exports the Janus primitive.
 */

export {
  Sheet,
  SheetTrigger,
  SheetClose,
  SheetContent,
  SheetHeader,
  SheetFooter,
  SheetTitle,
  SheetDescription,
} from "@janus-iam/ui/components/sheet";
