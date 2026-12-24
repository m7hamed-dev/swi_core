# swi_core

The layer the two SWI apps share: `swi_dashboard` (back office) and `swi`
(field app).

```yaml
dependencies:
  swi_core:
    path: ../swi_core
```

## What is in here

| Area | What it holds |
|---|---|
| `network` | `Result`, the Dio consumer, the request runner, and the exception-to-message mapping |
| `constants` | Icons, colours, spacing, sizes, messages |
| `helpers` | Money and date formatting, navigation extensions, list maths, validators |
| `logging` | `AppLog`, silent in release |
| `design` | The design system of both apps: the theme, measures, buttons, fields, dialogs, messages, loading and state views |
| `widgets` | Widgets that carry no app state |

## What is not, and why

Anything that reads app configuration or app state: the Dio interceptor (auth
token, locale, navigation on 401), the API executor (it shows dialogs), and
the asset paths. Those differ per app by design, and a package that reached for
them would not be a package.

## The design system

Both apps build their theme with `buildAppTheme(brightness)` and draw with the
parts below. A screen that needs a colour, a size or a radius takes it from
here, so that a change is made once and seen everywhere.

| For | Use |
|---|---|
| Colours | `context.appTokens`: `text`, `textMuted`, `surface`, `border`, `primaryText`… light and dark |
| Text | `AppTypography`: one scale, from `display` to `caption` |
| Measures | `AppSpacing`, `AppRadii`, `AppIconSize`, `AppControlSize`, `AppShadows`, `AppMotion` |
| Icons | `AppIcons`, never Material's `Icons`; `LeadingIcon` at the head of a row |
| Buttons, fields | `AppButton`, `AppPickerField`, `AppSegmented`, the themed `TextField` |
| Windows | `showAppPanel`, `showAppSheet`, `showAppDialog` |
| Messages | the toast for a result, `AppNotice` for a line that stays |
| States | `AppStateView` for empty, no results, offline, error, session ended and no permission; `AppSkeleton` while loading |
| Status | `StatusLabel`: a dot and a word, readable on both themes |
| Screen size | `AppScreen.of(context)`: phone under 768, tablet under 1024, desktop |
| Dates | `DateWords`: "أمس · 09:34" |

Colour says something or is not there: green, amber and red are for states
only, blue is for what can be pressed, everything else is neutral.

## Rules

- Nothing here imports from either app. The one-way dependency is the point.
- Nothing here logs unconditionally; `AppLog` is wrapped in `kDebugMode`.
- A widget that needs to know about theme or state takes it as a parameter, or
  reads it off the widget tree — never from a provider.
# swi_core
