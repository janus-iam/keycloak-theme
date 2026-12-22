/* Owned wrapper. Login pages keep importing #/components/ui/* so upstream
 * page files can stay unowned. This file re-exports the Janus primitive.
 */

export {
  InputGroup,
  InputGroupAddon,
  InputGroupButton,
  InputGroupText,
  InputGroupInput,
  InputGroupTextarea,
} from "@janus-iam/ui/components/input-group";
