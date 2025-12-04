static float Traction = 0.3;

class RollInfo {
  float x, y;
  int dir;
  float acceleration;
  float speed;

  RollInfo() {
    this(1, 0, 0);
  }

  RollInfo( int dir, float acceleration, float speed) {
    this.dir = constrain(dir, -1, 1);
    this.acceleration = acceleration;
    this.speed = speed;
  }

  float getDirection() {


    float power = dist(pmouseX, pmouseY, mouseX, mouseY);
    float v2 = dist(pmouseX, pmouseY, pmouseX, mouseY);


    if (power==0)
    {
      power = 1;
    }
    float sinSM = v2/power;
    return sinSM * power;
  }

  void startRolling(float dir) {

    this.acceleration = 5;
    this.speed=1;
    this.dir = (int)dir;
  }
  void startRolling(float dir, float r) {
    if (r==0) r=1;
    this.acceleration = 15/r;
    this.speed=1;
    this.dir = (int)dir;
  }



  boolean isRolling() {
    return speed>0;
  }


  void update() {

    if (speed<=0.1) {
      speed =0;
      return;
    }

    if (acceleration<=0) {
      speed *=Traction;
      return;
    }

    if (isRolling()) {
      speed += acceleration;
      acceleration *=Traction;
    }
  }

  void reverse() {
    dir *= -1;
  }

  void debug()
  {
    print("Acceleration: ", acceleration);
    print(" speed: ", speed);
    print(" dir: ", dir);
  }
}
