class GearManager {
  StaticGear bigGear;
  ArrayList<Gear> unStructuredGears;
  ArrayList<Gear> staticGearTail;


  void setStaticGear(StaticGear g)
  {
    this.bigGear = g;
    this.staticGearTail = new ArrayList<>();
  }
  void debug() {

    println("tail Size: ", staticGearTail.size() );
    println("================================");
    for (int i=0; i<staticGearTail.size(); i++)
    {
      println(staticGearTail.get(i));
    }
    println("================================");
  }


  ArrayList<Gear> constructTail(Gear start)
  {
    ArrayList<Gear> tail = new ArrayList<Gear>(); // visited
    ArrayList<Gear> stack = new ArrayList<Gear>(); // to visit

    stack.add(start);
    tail.add(start);

    while (!stack.isEmpty())
    {
      // pobieramy ostatni element (stack → DFS)
      Gear current = stack.remove(stack.size() - 1);

      // znajdź sąsiadów
      ArrayList<Gear> nearby = gearsInRange(current);

      for (Gear g : nearby)
      {
        if (!tail.contains(g))   // jeśli nie odwiedzony
        {
          tail.add(g);           // oznacz jako odwiedzony
          stack.add(g);          // dodaj do odwiedzenia
        }
      }
    }

    // nie dodawaj startu jeśli nie chcesz go w tail:
    tail.remove(start);
    this.staticGearTail = tail;
    return tail;
  }



  void rollAll()
  {
    for (Gear g : unStructuredGears)
    {
      g.rollinfo.startRolling(1, 1);
      g.debug();
    }
  }



  void rollNearby(Gear g)
  {
    ArrayList<Gear> gears = gearsInRange(g);

    for (Gear gea : gears)
    {
      // println("Rollling");
      // println("Gears: ", gears.size());
      gea.rollinfo.startRolling( g.rollinfo.dir*-1, g.r*1.5);
    }
  }

  ArrayList<Gear> gearsInRange(Gear gear)
  {
    ArrayList<Gear> gears = new ArrayList();
    for (Gear g : this.unStructuredGears)
    {
      if (gear==g) continue;
      if (g.state!= GearState.GEAR) continue;
      if (dist(gear.x, gear.y, g.x, g.y)< (gear.r+g.r)/2)
      {
        gears.add(g);
      }
    }
    return gears;
  }
}
