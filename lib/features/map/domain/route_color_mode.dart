enum RouteColorMode {
  brand,
  speed,
  altitude;

  /// A route recorded without altitude cannot be coloured by it.
  RouteColorMode forRoute({required bool hasAltitude}) =>
      this == altitude && !hasAltitude ? speed : this;

  RouteColorMode next({required bool hasAltitude}) =>
      switch (forRoute(hasAltitude: hasAltitude)) {
        brand => speed,
        speed => hasAltitude ? altitude : brand,
        altitude => brand,
      };
}
