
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
      p.getSettings(this.gm.staticGearTail);
    }

    p.grow(0.002, this.gm.staticGearTail.size());// Pass parameters from Geartail here
  }
}
