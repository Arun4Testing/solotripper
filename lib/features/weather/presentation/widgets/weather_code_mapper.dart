/// Maps a WMO weather code to (emoji, label).
(String, String) describeWeather(int c) => switch (c) {
  0 => ('☀️', 'Clear'),
  1 || 2 || 3 => ('⛅', 'Partly cloudy'),
  45 || 48 => ('🌫️', 'Fog'),
  >= 51 && <= 57 => ('🌦️', 'Drizzle'),
  >= 61 && <= 67 => ('🌧️', 'Rain'),
  >= 71 && <= 77 => ('❄️', 'Snow'),
  >= 80 && <= 82 => ('🌧️', 'Showers'),
  >= 95 => ('⛈️', 'Thunderstorm'),
  _ => ('☁️', 'Cloudy'),
};
