int sensor_w = 24;
int sensor_h = 32;
int pixelwidth = 20;

// server
String server = "pigeon02.local";
int frame_number = 0;

// text color
float textR = 255;
float textG = 255;
float textB = 255;

// slow number updates
int lastUpdate = 0;
int updateEvery = 1000; // 1 second

// stored stable readings
float maxC = 0;
float minC = 0;
float avgC = 0;

void settings() {
  size(pixelwidth * sensor_w, pixelwidth * sensor_h + 120);
}

void setup() {
  frameRate(1);
  textSize(20);
  noStroke();
}

void draw() {
  background(0);

  String url = "http://" + server + ":7878";
  String[] temps = loadStrings(url);

  if (temps == null || temps.length < sensor_h) {
    fill(255, 50, 50);
    text("Cannot reach " + server, 20, 40);
    return;
  }

  frame_number++;

  // data array
  int[][] data = new int[sensor_h][sensor_w];

  int maxTemp = -99999;
  int minTemp = 99999;
  int sumTemp = 0;
  int countTemp = 0;

  for (int y = 0; y < sensor_h; y++) {

    // prevent row too short → avoid crash
    String[] row = temps[y].split(",");
    int safeLen = min(row.length, sensor_w);

    for (int x = 0; x < safeLen; x++) {
      int t = int(row[x]);
      data[y][x] = t;

      if (t > maxTemp) maxTemp = t;
      if (t < minTemp) minTemp = t;

      sumTemp += t;
      countTemp++;
    }

    // fill missing values safely
    for (int x = safeLen; x < sensor_w; x++) {
      data[y][x] = minTemp;
      sumTemp += minTemp;
      countTemp++;
    }
  }

  float avgTemp = sumTemp / float(countTemp);

  // -----------------------------------------
  // Smooth text update (once per second)
  // -----------------------------------------
  if (millis() - lastUpdate > updateEvery) {
    maxC = maxTemp / 100.0;
    minC = minTemp / 100.0;
    avgC = avgTemp / 100.0;
    lastUpdate = millis();
  }

  // -----------------------------------------
  // Draw heatmap (same as your code)
  // -----------------------------------------
  for (int y = 0; y < sensor_h; y++) {
    for (int x = 0; x < sensor_w; x++) {

      float temp = data[y][x];
      float n = map(temp, minTemp, maxTemp, 0, 255);

      if (temp < 3100) {
        fill(n, n, n);
      } else {
        fill(n, n, 255 - n);
      }

      rect(x * pixelwidth, y * pixelwidth, pixelwidth, pixelwidth);
    }
  }

  // -----------------------------------------
  // Text Output (clean, stable)
  // -----------------------------------------
  fill(textR, textG, textB);
  text("Max (Skin?) : " + nf(maxC, 1, 2) + "°C", 10, height - 90);
  text("Min (Room?) : " + nf(minC, 1, 2) + "°C", 10, height - 60);
  text("Average     : " + nf(avgC, 1, 2) + "°C", 10, height - 30);
}
