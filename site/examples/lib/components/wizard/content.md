# Wizard

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [Form field](../form-field/) for a form that fits on one page.
- [Step progress](../step-progress/) for steps without fields, such as an order on its way.
- [Tabs](../tabs/) for parts that can be done in any order.

## Create a project

Press Next without a name to see the message. Give the project a name, skip the client and enter a rate. Turn Bill the hours off and the rate isn’t asked for. A finished step above the fields opens again.

## Shared behaviour

- **Keyboard and focus.** Enter in a field goes to the next step, and the focus to its first field. When something is wrong the focus goes there. After a step back it is on Next.
- **Screen readers.** A new step is read with its name and its place, such as "Step 2 of 3, Client". The steps are buttons where they can be opened.
- **Leaving.** The back button of a phone or a browser goes a step back. On the first step it leaves, and the app can ask before what was typed is lost.
- **Direction and type.** The first step is at the reading start. Where the names of the steps have no room, only the current one is shown.
- **Motion.** With Reduce Motion a step changes without sliding.
