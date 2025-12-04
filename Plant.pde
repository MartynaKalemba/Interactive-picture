
float minimal_tree_lifetime = 30;
float maximal_tree_lifetime = 120;


class Plant implements DyingObject {

  float angle = 25;
  int maxDepth = 8;

  float x, y;
  float plantHeight;
  float plantWidth;

  float branchLength;
  float shrinkFactor;
  float depth;
  float progress;

  float lifeTime;
  float currentLife;
  float ageFactor;

  float[] hueRange;
  float[] valueRange;
  float[] brightRange;

  ArrayList<Branch> branch;

  //Settings
  boolean centerBranch = false;
  boolean triangles = false;
  float chaos;

  Plant(float x, float y) {
    this.x = x;
    this.y = y;
    this.plantHeight = 10;
    this.plantWidth = 15;
    this.branchLength = 140;
    this.shrinkFactor = 0.7;
    this.depth = 0;
    this.progress = 0;
    this.ageFactor =6;
    this.chaos = 1;


    this.hueRange = new float[]{45, 115};
    this.valueRange = new float[]{0, 60};
    this.brightRange = new float[]{20, 80};

    this.branch = new ArrayList<Branch>();

    this.currentLife = 0;
    this.lifeTime = random(minimal_tree_lifetime, maximal_tree_lifetime) * frameRate;
  }

  void grow(float p, int tailLen)
  {
    if (tailLen==0) tailLen=1;
    plantHeight+=(1/plantHeight) * tailLen;
    if (this.progress>=maxDepth) return;
    this.progress+= p;
  }

  void growb()
  {

  }
  void drawBranches()
  {
    for(Branch b: branch)
    {
      b.drawBranch();
    }
  }

  void update() {
    //getSettings();
    aging();
    pushMatrix();
    translate(x, y);
    float dynamicAngle = angle + sin(frameCount * 0.02)*ageFactor;
    drawBranch(plantHeight, maxDepth-(int)progress, dynamicAngle);
    popMatrix();
  }

  void getSettings(ArrayList<Gear> gearList)
  {
    for (Gear g : gearList)
    {
      switch(g.type) {
      case BASIC:
        println("basic");
        break;
      case COLOR:
        println("color");
        hueRange[0] += random(-1, 1)*chaos;
        hueRange[1] += random(-1, 1)*chaos;
        break;
      case ANGLE:
        println("angle");
        angle+=random(-10, 10);
        break;
      case BRANCH:
        println("branch");
        centerBranch = !centerBranch;
        break;
      case TREE_NUMBER:
        println("triangles");
        triangles=!triangles;
        break;
      case CHAOS:
        println("Chaos");
        chaos = random(-1.5, 1.5);
        break;
      }
    }
    //Get settings from gears connected to the tree
  }

  void drawBranch(float len, int level, float angleDegrees) {
    if (level > maxDepth) return;

    float w = map(level, 0, maxDepth, 28, 4);
    float hue = map(level, 0, maxDepth, hueRange[0], hueRange[1]);
    float bright = map(level, 0, maxDepth, brightRange[0], brightRange[1]);
    float value = map(level, 0, maxDepth, valueRange[0], valueRange[1]);
    if (level<3) hue +=10;
    fill(hue, value, bright);

    // draw vertical branch segment
    if (this.triangles)
    {
      float cl =0;
      while (cl<=len)// Trójkątne zgrubienia
      {
        rect(0, 0, w, cl);
        cl+=0.1;
      }
    }


    rect(0, -len/2, w, len);

    // move to top of this branch
    translate(0, -len);


    if (level >= maxDepth) return;

    //We can add some randomness here

    if (centerBranch)
    {
      pushMatrix();
      drawBranch(len * shrinkFactor, level + 1, angleDegrees);
      popMatrix();
    }
    // left branch
    if (chaos>0)
    {
      pushMatrix();
      rotate(radians(2*angleDegrees));
      drawBranch(len * shrinkFactor, level + 1, angleDegrees);
      popMatrix();
    }

    pushMatrix();
    rotate(radians(-2*angleDegrees));
    drawBranch(len * shrinkFactor, level + 1, angleDegrees);
    popMatrix();
  }


  void aging() {
    this.currentLife++;
    if (currentLife > lifeTime/2) getOld();
    if (currentLife > lifeTime) onDie();
  }

  void getOld()
  {
    float t = constrain(currentLife / lifeTime, 0, 1);
    ageFactor = bezierPoint(6, 6, 10, 10, t);
  }

  void onDie() {

    plantHeight*=0.99;
    if (shouldBeExterminated())
    {
      fill(14, 20, 30);
      ellipse(x, y, 10, 10);
      //cool animation on the end
    }
  }

  boolean shouldBeExterminated() {
    if (plantHeight<9) return true;
    return false;
  }
}
