class Branch {

  Branch parent;
  float x, y;
  float height;
  float width;
  int level;
  float progress;
  float hue;
  float saturation;
  float value;
  float angle;

  Branch(float x, float y)
  {
    this.x = x;
    this.y = y;
  }
  Branch(Branch parent)
  {
    this.x = parent.x + parent.height*cos(parent.angle); //
    this.y = parent.y + parent.height*sin(parent.angle);
  }

  void drawBranch() {
    fill(hue, value, saturation);
    translate(x, y);
    pushMatrix();
    rotate(radians(2*angle));
    float mheight = map(progress, 0, 100, 0, height);
    rect(0, -mheight/2, width, mheight);
    popMatrix();
    // move to top of this branch
    translate(0, -mheight);
  }
}
