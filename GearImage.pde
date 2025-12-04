
// int height = 720;
// int width = 1280;
int numGears = 5;
ArrayList<Gear> gears = new ArrayList<Gear>();
GearManager gearManager = new GearManager();
StaticGear g;
Plant plant;
PImage bg;
void setup() {
  frameRate(24);
  // size(1280, 720);
  fullScreen();
  rectMode(CENTER);
  colorMode(HSB, 360, 100, 100);
  noStroke();
  background(189, 100, 66);
  fill(37, 100, 96);
  smooth(2);
  bg = loadImage("\\Images\\bg.png");

  gearManager.unStructuredGears = gears;

  plant = new Plant(width/2, height);
  for (int i = 0; i < numGears; i++) {
    gears.add(new Gear(random(0, width), random(0, height), gearManager));
  }
  g = new StaticGear(200, 200, gearManager);
  g.setPlant(plant);
  gears.add(g);

  gearManager.setStaticGear(g);
}


void mousePressed() {
  for (Gear d : gears) {
    d.onPressed();
  }
}

void mouseDragged() {
  for (Gear d : gears) {
    d.onDragged();
  }
}

void mouseReleased() {
  for (Gear d : gears) {
    d.onRelased();
  }
}

void mouseWheel(MouseEvent event) {
  for (Gear d : gears) {
    d.onMouseWheel(event.getCount());
  }
}

void draw() {
  //background(189, 100, 66);
  image(bg, 0, 0, width, height);
  //drawEnergyField();
  drawBlueprintBG();

  try {
    for (int i= gears.size()-1; i>=0; i-- ) {
      Gear d = gears.get(i);
      d.update();
      if (d.shouldBeExterminated()) {
        gears.remove(d);
      }
    }
    plant.update();
    if (plant.shouldBeExterminated()) {
      plant = new Plant(width/2, height);
      g.setPlant(plant);
    }
    respawnGears();
  }
  catch(NullPointerException e) {
    print(e);
  }
}

void keyPressed() {
  if (key == ' ') {
    for (Gear d : gears) {

      d.debug();
    }
    println("Gear size: ", gears.size());
  }
  gearManager.constructTail(g);
  if (key == 'd') {
    gearManager.debug();
  }
}

void drawBlueprintBG() {
  //background(10, 17, 34);

  stroke(30, 150, 200, 40);
  for (int x=0; x<width; x+=40) line(x, 0, x, height);
  for (int y=0; y<height; y+=40) line(0, y, width, y);

  // random blueprint scribbles
  // stroke(30, 150, 200, 60);
  // noFill();
  // for (int i=0; i<5; i++) {
  //   ellipse(random(width), random(height), random(40, 120), random(40, 120));
  // }
}

void drawEnergyField() {
  noStroke();
  for (int i=0; i<3; i++) {
    float z = millis()*0.0003 + i*10;
    fill(100 + i*50, 60, 80, 20);
    beginShape();
    for (int x=0; x<=width; x+=10) {
      float y = height/2 + noise(x*0.01, z)*200 - 100;
      vertex(x, y);
    }
    vertex(width, height);
    vertex(0, height);
    endShape(CLOSE);
  }
}
void drawFog() {
  loadPixels();
  float t = millis() * 0.0001;
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      float n = noise(x*0.005, y*0.005 + t);
      int c = color(0, 0, 20 + n*60);
      pixels[x + y*width] = c;
    }
  }
  updatePixels();
}



void respawnGears()
{

  if (gears.size()<=numGears)
  {
    gears.add(new Gear(random(0, width), random(0, height), gearManager));
  }
}

void drawMechanicalBackground() {
  // fade previous frame slightly (gives motion depth)
  noStroke();
  fill(0, 20);
  rect(0, 0, width, height);

  stroke(160, 140, 200, 60);  // soft metallic
  strokeWeight(2);
  noFill();

  int columns = 18;     // number of mechanical columns
  float spacing = width / float(columns);

  for (int i = 0; i < columns; i++) {
    float x = i * spacing + spacing/2;
    drawMechanicalColumn(x);
  }
}

// -------------------------------------------------------
// SIMPLE MECH COLUMN
// -------------------------------------------------------
void drawMechanicalColumn(float x) {

  float h = random(60, 220);   // trunk height
  float yBase = height;

  // main vertical pipe
  line(x, yBase, x, yBase - h);

  // add random angled side pipes
  int sideCount = (int)random(1, 4);

  for (int i = 0; i < sideCount; i++) {
    float y = yBase - random(h);
    float len = random(20, 50);
    float ang = random(-30, 30);

    pushMatrix();
    translate(x, y);
    rotate(radians(ang));
    line(0, 0, len, 0);
    popMatrix();

    // gear dot
    drawGearDot(x, y);
  }

  // gear at top
  drawGearDot(x, yBase - h);
}

// -------------------------------------------------------
// VERY SIMPLE GEAR DOT (cheap)
// -------------------------------------------------------
void drawGearDot(float x, float y) {
  float r = 4;
  fill(180, 120);
  noStroke();
  ellipse(x, y, r, r);

  // teeth (simple 4-spike shape)
  stroke(180, 120);
  strokeWeight(1);
  noFill();
  line(x - r, y, x + r, y);
  line(x, y - r, x, y + r);
}
