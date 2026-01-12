
float minimal_tree_lifetime = 30;
float maximal_tree_lifetime = 120;

enum LeavesShape {
  CIRCLE, GEAR, CLOUD
};

class Plant {

  float pulsation = 5;
  float x, y;
  float plantHeight;
  float plantWidth;
  float angleOffset = 0;

  float progress;

  float lifeTime;
  float currentLife;

  ArrayList<Branch> branch;

  //Settings
  float chaos;
  int cuttingRatio = 95; //The lower it is, more branches stay
  float hueRatio =0;
  PShape leavesShape = null;

  PShape gearShape = loadShape("Images/gear.svg");
  PShape cloudShape = loadShape("Images/leaves.svg");

  boolean dyingGear = false;
  boolean setAngle = false;

  Plant(float x, float y) {
    this.x = x;
    this.y = y;
    this.plantHeight = 20;
    this.plantWidth = 20;
    this.progress = 0;
    this.chaos = 1;

    this.gearShape.disableStyle();
    this.cloudShape.disableStyle();

    this.currentLife = 0;
    this.lifeTime = random(minimal_tree_lifetime, maximal_tree_lifetime) * frameRate;


    this.branch = new ArrayList<Branch>();
    branch.add(new Branch(x, y, 0, plantHeight, plantWidth, 0));
  }

  ///GROWING FUNCTIONS

  void grow(float p, int tailLen) {
    this.progress+= p;

    for (Branch b : branch)
    {
      b.progress(p);
    }

    for (Branch b : branch)
    {
      if (!b.isGrown()) return;
    }
    plantHeight+=(1/plantHeight) * tailLen;

    if (isDying()) return;

    ArrayList<Branch> branchesToGrowOn = getRandomBranches();
    for (Branch b : branchesToGrowOn)
    {
      Branch freshBranch = setBranch(b);
      branch.add(freshBranch);
    }
  }

  ArrayList<Branch> getRandomBranches()
  {

    ArrayList<Branch> randomBranches = new ArrayList();
    for (Branch b : branch)
    {
      if (!b.isGrown()) continue;
      if (isTop(b)) randomBranches.add(b);
    }
    ArrayList<Branch> toRemove = new ArrayList();
    for (Branch b : randomBranches)
    {
      float rando = random(0, 100);
      if (rando<cuttingRatio) toRemove.add(b);
    }
    randomBranches.removeAll(toRemove);
    return randomBranches;
  }

  void drawBranches()
  {
    if (shouldBeExterminated()) return;
    branch.get(0).updateH(this.plantHeight/branch.size());
    for (Branch b : branch)
    {
      b.progress(this.plantHeight);
      b.updateH(this.plantHeight);
      b.drawBranch();
      if (b.leavesSize>0 && !isTop(b)) b.removeLeaves();
      if (isTop(b)) b.drawLeaves();
    }
  }

  boolean isTop(Branch b)
  {
    if (!b.isGrown()) return false;
    if (b.child==null) return true;
    Branch last = branch.get(branch.size()-1);

    if (b.level >= last.level-1) {

      return true;
    }

    return false;
  }


  ///DYING FUNCTIONS
  void aging() {
    if (dyingGear) this.currentLife+= branch.get(branch.size()-1).level;
    this.currentLife++;
    if (isDying()) onDie();
  }

  boolean isDying()
  {
    //Probably we should add a condition about tree size
    if (!dyingGear) return false;
    if (currentLife > lifeTime) return true;
    return false;
  }

  void onDie() {
    for (Branch b : branch)
    {
      b.age();
    }
    int s = branch.size();
    if (shouldBeExterminated()) return;
    for (int i=s-1; i>=0; i--)
    {
      Branch b = branch.get(i);
      if (b.shouldBeExterminated()) branch.remove(b);
    }
  }

  boolean shouldBeExterminated() {
    if (branch.size()<1) return true;
    return false;
  }

  //SETTING FUNCTIONS
  void setLeavesShape(LeavesShape lShape)
  {
    switch(lShape) {
    case CIRCLE:
      this.leavesShape = null;
      break;
    case GEAR:
      this.leavesShape = gearShape;
      break;
    case CLOUD:
      this.leavesShape = cloudShape;
      break;
    }
  }
  void setHue(float hue)
  {
    this.hueRatio = hue;
  }
  void setPulsation(float pulse)
  {
    this.pulsation = pulse;
  }
  void setDensity(int density)
  {
    this.cuttingRatio = density;
  }
  void setAngle(float a)
  {
    this.angleOffset = a;
  }
  void setDying()
  {
  }

  Branch setBranch(Branch parent)
  {
    Branch setted = new Branch(parent);
    setted.hue += hueRatio;
    setted.pulsation = pulsation;
    setted.leavesShape = leavesShape;
    if (setAngle) {
      if (random(100)>90) angleOffset*=-1;
      setted.angle = parent.angle + angleOffset;
    }
    return setted;
  }

  void update() {
    aging();
    pushMatrix();
    drawBranches();
    popMatrix();
  }
}
