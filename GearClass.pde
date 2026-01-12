

static final float gravity = 0.25;
static final float easing = 0.08;
static final float minimal_radious = 50;
static final float maximal_radious = 120;
static final float minimal_lifetime = 20;
static final float maximal_lifetime = 60;

enum GearState {
  IDLE, PULSING, GEAR
};
enum GearTreeInteractionType {
  ANGLE, COLOR_PLUS, COLOR_MINUS, PULSATION, SHAPE, REGRESS
}

class Gear implements DyingObject {
  float x, y;
  float r;
  float velocity;
  float pulseSpeed;
  float timeOffset;
  float lifeTime;
  float currentLife;
  PShape gear, grunge;
  PImage maskImg;
  boolean isPressed;
  RollInfo rollinfo;

  GearManager gearManager;

  GearState state;
  GearTreeInteractionType type;

  Gear(float x, float y, GearManager m) {
    this.x = x;
    this.y = y;
    this.state = GearState.IDLE;
    this.isPressed = false;
    this.type = getRandomType();
    rollinfo = new RollInfo();
    rollinfo.x =x;
    rollinfo.y = y;
    // this.type = getRandomType();
    // getRandomType();
    grunge = loadShape("\\Images\\Grunge.svg");
    gear.disableStyle();
    grunge.disableStyle();
    r = random(minimal_radious, maximal_radious);
    pulseSpeed = random(0.05f, 0.1f);
    timeOffset = random(TWO_PI);
    lifeTime = random(minimal_lifetime, maximal_lifetime) * frameRate;
    this.gearManager = m;
  }


  GearTreeInteractionType getRandomType()
  {
    GearTreeInteractionType[] vals = GearTreeInteractionType.values();
    int i = (int)random(vals.length);
    String path = "\\Images\\gear" + i + ".svg";
    // println(path);
    gear = loadShape(path);
    return vals[i];
  }


  void update() {
    switch (state) {
    case IDLE:
      fill(37, 100, 96);
      ellipse(x, y, r, r);
      break;
    case PULSING:
      pulse();
      break;
    case GEAR:

      if (rollinfo.isRolling()) {
        aging();
        roll();
        break;
      }

      gear();

      break;
    }
  }


  void setCoordinates() {
    this.x = mouseX;
    this.y = mouseY;
  }

  void pulse() {
    fill(37, 100, 96);
    float pulse = sin(frameCount * pulseSpeed + timeOffset) * 10;
    r = constrain(r, minimal_radious-10, maximal_radious-10);
    ellipse(x, y, r + pulse, r + pulse);
  }

  void aging()
  {
    currentLife++;
    float t = constrain(currentLife / lifeTime, 0, 1);
    float intensity = bezierPoint(0, 0, 360, 360, t);
    if (currentLife > lifeTime) onDie();
    maskImg = createAnimatedMask(intensity, grunge, gear);
  }

  void gear() {
    float xPos =  x - r / 2;
    float yPos =  y - r / 2;
    fill(0, 0, 0);
    shape(gear, xPos, yPos, r, r);
    if (maskImg!=null)
    {
      image(maskImg, xPos, yPos, r, r);
    }
  }

  void roll() {
    pushMatrix();
    translate(x, y);
    rotate(radians(frameCount) * rollinfo.dir * rollinfo.speed);
    float xPos =  0 - r / 2;
    float yPos =  0 - r / 2;
    fill(0, 0, 0);
    shape(gear, 0 - r / 2, 0 - r / 2, r, r);
    if (maskImg!=null)
    {
      image(maskImg, xPos, yPos, r, r);
    }
    rollinfo.update();
    popMatrix();
    if (this.gearManager!=null) gearManager.rollNearby(this);
  }

  void updateState() {
    switch (this.state) {
    case IDLE:
      this.state = GearState.PULSING;
      break;
    case PULSING:
      this.state = GearState.GEAR;
    case GEAR:

      break;
    }
  }

  boolean isMouseOver() {
    return dist(mouseX, mouseY, x, y) < r /2;
  }
  boolean isPMouseOver() {
    return dist(pmouseX, pmouseY, x, y) < r/2;
  }

  boolean isInsideZone() {
    return dist(mouseX, mouseY, x, y) < r / 4;
  }

  void onMouseWheel(float dir)
  {
    if (!isMouseOver())
    {
      return;
    }
    rollinfo.startRolling(dir, r);
  }


  void onPressed() {
    if (isMouseOver())
    {
      if (isInsideZone())
      {
        isPressed = true;
        debug();
      }
      if (!isInsideZone()) {

        rollinfo.startRolling(0.000001);
      }
      updateState();
    }
  }

  void onDragged() {
    if (isPressed)
    {
      setCoordinates();
    }
    if (rollinfo.isRolling() &&isPMouseOver())
    {
      float dir = rollinfo.getDirection();
      rollinfo.startRolling(dir);
    }
  }

  void onRelased() {
    isPressed = false;
  }

  public void onDie() {
    float targetY = height *1.3;

    velocity += gravity;
    y += velocity;

    if (y > targetY) {
      y = targetY;
      velocity *= -0.6;
    }

    y = lerp(y, targetY, easing);
  }

  boolean shouldBeExterminated()
  {
    if (this.x>=width*1.2 || this.y>=height*1.2)
    {
      return true;
    }
    return false;
  }

  PImage createAnimatedMask(float intensity, PShape rust, PShape gear) {
    int radious = (int)r;
    PGraphics circleLayer = createGraphics(radious, radious);
    PGraphics rustLayer = createGraphics(radious, radious);

    rustLayer.beginDraw();
    rustLayer.background(0);
    rustLayer.noStroke();
    rustLayer.fill(intensity, intensity, intensity);

    for (int yi = 0; yi < radious; yi += 120) {
      rustLayer.shape(rust, 0, 0, 100, 200);
    }
    rustLayer.endDraw();

    circleLayer.beginDraw();
    circleLayer.background(0, 0);
    circleLayer.shape(gear, 0, 0, radious, radious);
    circleLayer.endDraw();

    PImage maskBase = rustLayer.get();
    maskBase.mask(circleLayer.get());
    return maskBase;
  }

  void debug()
  {
    println("------ Object Info ------");
    println("Position: (" + x + ", " + y + ")");
    println("Radius: " + r);
    println("Velocity: " + velocity);
    println("Pulse speed: " + pulseSpeed);
    println("Time offset: " + timeOffset);
    println("Lifetime: " + lifeTime);
    println("Current life: " + currentLife);
    println("Pressed: " + isPressed);
    println("type: "+ type);
  }
}
