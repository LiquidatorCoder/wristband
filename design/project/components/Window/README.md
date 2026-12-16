The container for everything on the canvas. A screen is a stack of windows with `space-4` or `space-6` between them; windows never nest.

You provide `title`, the children, and optionally `footer`, `onClose` and `flush` (no padding, for lists and stacks).

- `tone="ink"` (default): black bar, for anything at rest.
- `tone="active"`: violet bar with grooves, for the one window waiting on the person. At most one per screen.
- `tone="plain"`: cream bar, for quiet groups.
- Show a close box only when closing works.
