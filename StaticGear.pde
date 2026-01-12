
class StaticGear extends Gear {

  Plant p;
  GearManager gm;
  int tailToggle;


  StaticGear(float x, float y, GearManager m) {
    super(x, y, m);
    this.state = GearState.GEAR;
    this.r = 160;
    this.maskImg = null;
    this.gm = m;
    this.tailToggle =0;
  }
  void setPlant(Plant plant)
  {
    this.p = plant;
  }

  @Override
    void onDragged() {
  }
  @Override
    void onDie()
  {
  }
  @Override
    void onPressed() {
  }
  @Override
    PImage createAnimatedMask(float intensity, PShape rust, PShape gear)
  {
    return null;
  }
  @Override
    void roll()
  {
    super.roll();
    if (p==null) return;

    gm.constructTail(this);
    if (this.gm.staticGearTail.size()!= tailToggle)
    {
      tailToggle = this.gm.staticGearTail.size();
      getSettings();
    }

    p.grow(1, this.gm.staticGearTail.size());// Pass parameters from Geartail here
  }

  void getSettings()
  {
    float hue =0;
    int density = 90;
    int treeShape = 0;
    int pulsation = 0;
    float angle = 0;
    p.dyingGear = false;
    p.setAngle = false;
    for (Gear g : this.gm.staticGearTail)
    {
      switch (g.type) {
      case ANGLE:
        p.setAngle = true;
        angle+= PI/6;
        break;
      case COLOR_PLUS:
        hue +=30;
        break;
      case COLOR_MINUS:
        hue-=30;
        break;
      case PULSATION:
        pulsation +=3;
        pulsation = pulsation%10;
        break;
      case SHAPE:
        treeShape++;
        break;
      case REGRESS:
        p.dyingGear = true;
        break;
      }
    }
    //Constrain values

    density = constrain(density, 85, 99);
    pulsation = constrain(pulsation, 0, 10);
    treeShape = treeShape%3;

    p.setHue(hue);
    p.setPulsation(pulsation);
    p.setDensity(density);
    p.setAngle(angle);
    switch(treeShape)
    {
    case 0:
      p.setLeavesShape(LeavesShape.CIRCLE);
      break;
    case 1:
      p.setLeavesShape(LeavesShape.CLOUD);
      break;
    case 2:
      p.setLeavesShape(LeavesShape.GEAR);
      break;
    }
  }
}
