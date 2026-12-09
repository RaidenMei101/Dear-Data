import processing.sound.*;

SoundFile sorrow, anger, curiosity, affection;
SoundFile horror, shock, hope, awe, reflection; //declaring each emotion's variable on seperate lines for readability

SoundFile currentSound;

ArrayList<Observation> observations = new ArrayList<Observation>(); //used an array list so the list can grow dynamically, even though I won't add more its good practice generally

int hpCount = 0;
int tgCount = 0; //intialising hells paradise and tokyo ghoul observations to 0

boolean showCount = false; //keeping the count on my sketch as false unless c is pressed
boolean muted = false; // and sound is enabled by default because boolean is false

Observation hovered; //stores currently hovered observation
Observation previousHover; //previousHover stores what was hovered right before and comparing these prevents the sound restarting every inch of the mouse whikst you are on the same thing

void setup() {
  fullScreen(P2D); //p2D uses the computers gpu to make rendering more efficient
  smooth(4); //anti alliasing to 4 which is the second best (10 is best)
  textAlign(CENTER, CENTER);

  loadData(); //my custom method that reads csv and creates the observation objects which are then stored inside the arraylist

  // Here I am creating new instances of the SoundFile class which then loads the sound file and assigns them to the previously declared variables

  sorrow = new SoundFile(this, "sorrow.wav");
  anger = new SoundFile(this, "anger.wav");
  curiosity = new SoundFile(this, "curiosity.wav");
  affection = new SoundFile(this, "affection.wav");
  horror = new SoundFile(this, "horror.wav");
  shock = new SoundFile(this, "shock.wav");
  hope = new SoundFile(this, "hope.wav");
  awe = new SoundFile(this, "awe.wav");
  reflection = new SoundFile(this, "reflection.wav");
}

void draw() {
  background(15, 14, 20);

  fill(245, 235, 225);
  textSize(32);
  text("THE ANATOMY OF EMOTION", width/2, 55);

  float x1 = width * 0.25;
  float y1 = height * 0.40;

  float x2 = width * 0.70; 
  float y2 = height * 0.57; //these 4 are just for positioning of the anatomical structures, I used percentages so my forms can adapt to any screen size and still output the same

  float r = min(width, height); //controls size of structure

  int hp = 0;
  int tg = 0; //these are the branch counters, which are also intialised at 0

  hovered = null; //resetting hovered to null so the program knows what we are on all the time
  float nearest = 8; //the mouse must be LESS than 8 pixels away from any branch for that one to become selected

  for (Observation o : observations) { //I used a for-each loop which temporarily renames only the CURRENT observation object to o, this was done so I can perform the same operations on all 100 objects 

    if (o.anime.contains("paradise")) {
      o.position(x1, y1, TWO_PI*hp/hpCount,
        r*0.27, r*0.045);
      hp++; from lines 62 - 65, I am firstly determining wether the observation is from Hells Paradise, and then positioning it accordingly, TWO_PI represents a full 360 degrees circle so dividing by hpCount = 25/360 which allow each branch to be positioned at a different angle
    } else {
      o.position(x2, y2, TWO_PI*tg/tgCount,
        r*0.37, r*0.065);
      tg++;
    } // I am doing the same thing for Tokyo Ghoul but I am creating a larger radius for my anatomical visualisation as that Anime contains more observations

   float d = o.mouseDistance();

    if (d < nearest) {
      nearest = d;
      hovered = o;
    }

    o.display(false);
  } // 72 - 80 Checks how far the mouse is from all branches and ensures only the less than 8 pixels away branch is selected

  drawCore(x1, y1, r*0.045);
  drawCore(x2, y2, r*0.065); //these 2 are how the inner circles for each Anime visualisation are drawn

  if (hovered != null) {
    hovered.display(true); //basically, this is the hovered effect

    // Trigger sound when entering a new branch

    if (hovered != previousHover && !muted) {
      playEmotion(hovered.col);
    }
  }

  previousHover = hovered; //hovered becomes previouslyHover 

  // Optional observation counts, when C is pressed

  if (showCount) {
    fill(240);
    textSize(22);
    text(hpCount, x1, y1);
    text(tgCount, x2, y2);
    text("Total observations: " + observations.size(),
      width/2, height-35);
  }
}

// Play the sound associated with each colour

void playEmotion(color col) { //does not return anything but this custom method allows a colour parameter, and plays the sound

  SoundFile nextSound; //Stores what will be played

  if (col == #79A9E0) {
    nextSound = sorrow; //if the colour is for sorrow, the temporary variable nextSound will be assigned to Sorrow, ready to be played
  }
  else if (col == #F26D78) {
    nextSound = anger;
  }
  else if (col == #BA94F5) {
    nextSound = curiosity;
  }
  else if (col == #F3A0C1) {
    nextSound = affection;
  }
  else if (col == #A2C5C4) {
    nextSound = horror;
  }
  else if (col == #F5CC75) {
    nextSound = shock;
  }
  else if (col == #A5D9A2) {
    nextSound = hope;
  }
  else if (col == #8DDDE8) {
    nextSound = awe;
  }
  else {
    nextSound = reflection;
  }

  // Prevent sounds from repeatedly restarting
  // when exploring branches of the same emotion

  if (nextSound == currentSound &&
      nextSound.isPlaying()) {
    return;
  }

  // Prevent multiple sounds overlapping

  if (currentSound != null) {
    currentSound.stop();
  }

  currentSound = nextSound;
  currentSound.amp(0.5); //50% was a good choice because some sounds were quite loud
  currentSound.play();
}

// Read the CSV

void loadData() {

  String[] lines = loadStrings("data.csv");

  if (lines == null) return; //to prevent errors if thr csv failes to load, it just exits

  String date = "";
  String anime = ""; //because I have blank boxes for these columns, these are used so the program remembers the previous date and anime

  for (int i = 0; i < lines.length; i++) { //goes through all lines of csv

    String[] data = split(lines[i], ','); //seperates values with commas

    if (data.length < 6) continue; //skips any row with less than 6 values

    String series = data[2].toLowerCase(); //index 2 [2] is my anime heading so this converts  the anime name to lowercase

    if (series.contains("paradise") ||
        series.contains("ghoul")) {
      anime = series; //here anime is being temporarily stored as series as is needs to be remembered and that row contains blank rows
    }

    int number = int(trim(data[0])); //trim removes blank space

    if (number <= 0) continue;

    if (!trim(data[1]).equals("")) { //Check whether the date cell is not empty
      date = trim(data[1]); //Only update the date when a new date is provided
    }

    String emotion = data[5]; //retrieve the emotion from the sixth column (because index starts at 0!)

    for (int j = 6; j < data.length; j++) {
      emotion = emotion + "," + data[j]; //Since I had multiple emotions for one word (because the emotions were really complex!) this ensures that the seperated emotions are not lost, and are back in the emotion string
    }

    observations.add(new Observation(
      number, date, anime, data[3], data[4], emotion));

    if (anime.contains("paradise")) {
      hpCount++;
    } else {
      tgCount++;
    }
  }

  println("Hell's Paradise:", hpCount);
  println("Tokyo Ghoul:re:", tgCount);
  println("Total:", observations.size());
}

// Draw the circular centres

void drawCore(float x, float y, float r) {

  fill(15, 14, 20);
  stroke(160, 140, 155);
  strokeWeight(1.5);
  circle(x, y, r*2);

  noFill();
  stroke(85, 70, 85);
  circle(x, y, r*1.75);
}

// Keyboard controls

void keyPressed() {

  if (key == 'c' || key == 'C') {
    showCount = !showCount;
  }

  if (key == 's' || key == 'S') {
    save("AnatomyOfEmotion.png");
  }

  if (key == 'm' || key == 'M') {

    muted = !muted;

    if (muted && currentSound != null) {
      currentSound.stop();
    }

    previousHover = null;
  }
}

// Each observation is an individual object

class Observation {

  int number;
  String date, anime, character, episode, emotion;

  int ep = 1;
  int season = 1;

  color col;

  float sx, sy, ex, ey;
  float c1x, c1y, c2x, c2y;
  float angle;

  Observation(int n, String d, String a,
    String c, String e, String em) {

    number = n;
    date = d;
    anime = a;
    character = c;
    episode = e;
    emotion = em;

    col = emotionColour(emotion);

    String[] parts = split(trim(episode), 'E');

    if (parts.length > 1) {
      ep = int(parts[1]);
    }

    if (parts[0].equals("S2")) {
      season = 2;
    }
  }

  // Calculate the shape and length of each branch

  void position(float x, float y, float a,
    float radius, float root) {

    angle = a - HALF_PI;

    float length = radius *
      map(constrain(ep, 1, 14), 1, 14, 0.65, 1);

    float bend = sin(number*2.4)*0.22;

    sx = x + cos(angle)*root;
    sy = y + sin(angle)*root;

    ex = x + cos(angle)*length;
    ey = y + sin(angle)*length;

    c1x = x + cos(angle-bend)*length*0.4;
    c1y = y + sin(angle-bend)*length*0.4;

    c2x = x + cos(angle+bend)*length*0.8;
    c2y = y + sin(angle+bend)*length*0.8;
  }

  // Detect the mouse along the entire branch

  float mouseDistance() {

    float nearest = 10000;

    for (int i = 0; i <= 50; i++) {

      float t = i/50.0;

      float x = bezierPoint(sx, c1x, c2x, ex, t);
      float y = bezierPoint(sy, c1y, c2y, ey, t);

      nearest = min(nearest,
        dist(mouseX, mouseY, x, y));
    }

    return nearest;
  }

  // Draw each observation

  void display(boolean active) {

    noFill();
    stroke(col);
    strokeWeight(1.8);

    if (active) {
      strokeWeight(4);
    }

    bezier(sx, sy, c1x, c1y, c2x, c2y, ex, ey);

    noStroke();
    fill(col);

    float tip = 6;

    if (active) {
      tip = 10 + sin(frameCount*0.15)*3;
    }

    if (season == 1) {
      circle(ex, ey, tip);
    } else {
      rectMode(CENTER);
      rect(ex, ey, tip, tip);
      rectMode(CORNER);
    }
  }
}

// Nine emotional colour categories

color emotionColour(String emotion) {

  String e = emotion.toLowerCase();

  // Sorrow

  if (e.contains("grief") || e.contains("sorrow") ||
      e.contains("devastat") || e.contains("anguish") ||
      e.contains("melanch") || e.contains("distress") ||
      e.contains("heartbreak") || e.contains("sad"))
    return #79A9E0;

  // Anger

  else if (e.contains("anger") || e.contains("frustrat") ||
           e.contains("indigna") || e.contains("distrust"))
    return #F26D78;

  // Curiosity

  else if (e.contains("curios") || e.contains("fascinat") ||
           e.contains("intrigu") || e.contains("captivat"))
    return #BA94F5;

  // Affection

  else if (e.contains("affection") || e.contains("admiration") ||
           e.contains("empathy") || e.contains("tender") ||
           e.contains("compassion") || e.contains("sympathy"))
    return #F3A0C1;

  // Horror and fear

  else if (e.contains("horror") || e.contains("fear") ||
           e.contains("disturb") || e.contains("disgust") ||
           e.contains("revulsion") || e.contains("anxious"))
    return #A2C5C4;

  // Shock

  else if (e.contains("astonish") || e.contains("shock") ||
           e.contains("disbelief") || e.contains("bewilder") ||
           e.contains("incredul"))
    return #F5CC75;

  // Hope

  else if (e.contains("hope") || e.contains("triumph") ||
           e.contains("anticipation") || e.contains("optimism"))
    return #A5D9A2;

  // Awe

  else if (e.contains("awe") || e.contains("wonder"))
    return #8DDDE8;

  // Reflection and other emotions

  else return #DDD2C2;
}
