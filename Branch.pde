float maxProgress = 1000;
float[] lifetimeRange = {0, 5};
float colorSteps = 25;

class Branch {

  Branch parent;
  Branch child;
  float x, y;
  float branchHeight;
  float width;
  int level;
  float progress;
  float hue;
  float saturation;
  float value;
  float angle;
  float leavesSize;
  float maxLeavesSize;
  float pulsation;

  float lifetime;
  float currlife;
  float fallingVelocity;

  PShape leavesShape = null;
  boolean leaves = true;

  float[] hueRange = new float[]{45, 150};
  float[] valueRange= new float[]{0, 40};
  float[] saturationRange = new float[]{20, 100};

  Branch(float x, float y, int lvl, float branchHeight, float width, float angle)
  {


    this.x = x;
    this.y = y;
    this.level = lvl;
    this.hue = map(level, 0, colorSteps, hueRange[0], hueRange[1]);
    this.value = map(level, 0, colorSteps, valueRange[0], valueRange[1]);
    this.saturation = map(level, 0, colorSteps, saturationRange[0], saturationRange[1]);
    this.branchHeight = branchHeight;
    this.width = width;
    this.angle = angle;
    this.progress = 0;
    this.leavesSize = 0;
    this.maxLeavesSize =0;
    this.parent=null;
    this.child = null;
    this.pulsation = 2;
  }

  Branch(Branch parent)
  {
    parent.child = this;
    this.x = parent.x + parent.branchHeight*sin(parent.angle);
    this.y = parent.y - parent.branchHeight*cos(parent.angle);
    this.level = parent.level+1;
    this.branchHeight = parent.branchHeight;
    this.width = parent.width/this.level;
    this.progress = 0;
    this.angle = random(-PI/2, PI/2);
    this.lifetime = random(lifetimeRange[0], lifetimeRange[1]) * frameRate;
    this.currlife = 0;
    this.fallingVelocity = 0.01;

    //Adjustable
    this.maxLeavesSize =  random(10, constrain( this.level*3, 5, 200)); //abs(this.level*2/(log(this.level)+10))*
    this.leavesSize = 0;
    this.pulsation = 0;

    this.hue = map(level, 0, colorSteps, hueRange[0], hueRange[1]);
    this.value = map(level, 0, colorSteps, valueRange[0], valueRange[1]);
    this.saturation = map(level, 0, colorSteps, saturationRange[0], saturationRange[1]);

    this.value = parent.value+4;
    this.saturation = parent.saturation+4;
  }

  void progress(float value) {
    if (this.progress>maxProgress) return;
    this.progress+=value;
  }

  boolean isGrown()
  {
    if (progress >= maxProgress) return true;
    return false;
  }

  void recalc()
  {
    if (parent==null) return;
    this.x = parent.x + parent.branchHeight*sin(parent.angle);
    this.y = parent.y - parent.branchHeight*cos(parent.angle);
  }

  void drawBranch() {
    fill(hue, value, saturation);
    recalc();
    pushMatrix();
    translate(x, y);
    rotate(angle);
    float mbranchHeight = map(progress, 0, maxProgress, 0, branchHeight);
    rect(0, 0, width, -mbranchHeight);
    popMatrix();
  }

  void age() {

    this.currlife+=1;

    this.hue -=1;
    this.value -=1;

    if (currlife >= lifetime) this.onDie();
  }

  void onDie()
  {
    fallingVelocity+=0.1;
    y+= fallingVelocity;
  }

  boolean shouldBeExterminated() {
    if (y>height) return true;
    return false;
  }

  void drawLeaves()
  {
    float newX, newY;
    newX = x + branchHeight*sin(angle); //-this.leavesSize/2
    newY = y - branchHeight*cos(angle);//+this.leavesSize/2
    pushMatrix();

    this.leavesSize +=2;
    this.leavesSize = constrain(this.leavesSize, 0, maxLeavesSize);
    translate(newX, newY);
    leavesShape();

    popMatrix();
  }

  void leavesShape()
  {
    fill(hue, value, saturation);
    if (leaves&& leavesShape!=null)
      shape(leavesShape, 0, 0, leavesSize+pulsation*sin(frameCount*0.01), leavesSize+pulsation*sin(frameCount*0.01));
    else
      circle(0, 0, leavesSize+pulsation*sin(frameCount*0.01));
  }

  void removeLeaves() {
    float newX, newY;
    newX = x + branchHeight*sin(angle);
    newY = y - branchHeight*cos(angle);
    pushMatrix();
    translate(newX, newY);

    this.leavesSize-=0.1;

    leavesShape();

    popMatrix();
  }

  void updatebranchHeight(float val)
  {
    this.branchHeight=val;
    this.width=val/2*(this.level+1);
  }

  void updateH( float val)
  {
    this.branchHeight=val;
    this.width=val/(this.level+1);
  }
}
