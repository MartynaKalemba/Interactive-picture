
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
  image(bg, 0, 0, width, height);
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

  stroke(30, 150, 200, 40);
  for (int x=0; x<width; x+=40) line(x, 0, x, height);
  for (int y=0; y<height; y+=40) line(0, y, width, y);
}



void respawnGears()
{

  if (gears.size()<=numGears)
  {
    gears.add(new Gear(random(0, width), random(0, height), gearManager));
  }
}
