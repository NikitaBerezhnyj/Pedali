# Design System: Pedali

Pedali follows the [Kolo design system](https://github.com/NikitaBerezhnyj/kolo-core/blob/main/DESIGN.md). Theme, header, bottom action, states, dialogs and settings come from `kolo_app`; read that document before adding or changing UI. Only the differences are listed here.

## Accent

Seed `#EF6C00` (`PedaliApp.seed`). A warm seed, so buttons and marks are the icon's orange with white labels; accent text reads `context.koloColors.accent`.

## Structure

- Tabs, as in Bloody: Home (this month's distance, the last ride, the start button), Rides (by month), Progress (statistics and achievements).
- A finished ride opens its details; newly unlocked achievements open over them.
- Recording: the map under a sheet that drags between collapsed, default and half height.
- Ride details: the numbers, then the map, then the records the ride holds.

## Domain colors

- **Route on the map and position dot:** the seed itself, so it stays visible on light tiles in the dark theme.
- **Route ends:** `RouteColors` (`lib/app/route_colors.dart`).
- **Speed gradient:** `SpeedColorScale.palette`, the same in both themes.

## Own components

- `AppCircleButton`: round controls of the recording and map screens. Over a map it has an outline instead of a shadow.
- `RouteLegend`: the scale of the route colors, on the same surface and edge as the map buttons.
- Map controls sit in a column at the top right, the legend bottom left; the bottom right belongs to the map attribution.
- `StatRow`: equal columns of a value over its label.
- Share cards: fixed 360dp images in the light accent, whatever the app theme is.
