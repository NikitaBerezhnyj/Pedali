# Design System: Pedali

Pedali follows the [Kolo design system](https://github.com/NikitaBerezhnyj/kolo-core/blob/main/DESIGN.md). Theme, header, bottom action, states, dialogs and settings come from `kolo_app`; read that document before adding or changing UI. Only the differences are listed here.

## Accent

Seed `#EF6C00` (`PedaliApp.seed`).

## Domain colors

- **Route on the map and position dot:** the seed itself, not `primary`, so it stays visible on light tiles in the dark theme.
- **Route ends:** `RouteColors` (`lib/app/route_colors.dart`).
- **Speed gradient:** `SpeedColorScale.palette`, the same in both themes.

## Own components

- `AppCircleButton`: round controls of the recording and map screens. Over a map it has an outline instead of a shadow.
- Share cards: fixed 360dp images in the light accent, whatever the app theme is.
