#define EAplus 2
#define EBplus 3

#define DIR 5
#define ENA 6
#define PUL 7

#define SPEED 1000

#define depth1 31000L
#define depth2 62000L
#define depth3 124000L

#define depthOneTime 7000
#define depthTwoTime 14000
#define depthTreeTime 21000

#include <Encoder.h>

Encoder encoder(EAplus, EBplus);
long position = 0;
long originalPosition;
long track = 0;
int level = 0;
bool start = false;
bool reel = false;
bool recording = false;
unsigned long startMillis;
unsigned long currentMillis = 0;
unsigned long ping = 0; 
const unsigned long recordingMillis = 60000;
unsigned long verystart = 0;
unsigned long duration = 0;
unsigned long overall = 0; 


void setup()
{
  pinMode(ENA, OUTPUT);
  pinMode(DIR, OUTPUT);
  pinMode(PUL, OUTPUT);

  digitalWrite(ENA, LOW);       // Enable motor driver (LOW = enable)
  digitalWrite(DIR, HIGH);      // Default direction (Clockwise on Portside, Counter-Clockwise on StarBoard Side)
  position = encoder.read();
  originalPosition = position;

  Serial.begin(115200);         // Initialize the Serial monitor for debugging
}


void loop() 
{
    while (Serial.available() > 0) 
    {
      int receivedChar = Serial.read();

      if (receivedChar == 22)
      {
        Serial.write(23);
        if(!start)
        {
          Serial.write(23);
          digitalWrite(DIR, HIGH);
          verystart = millis(); 
          ping = millis();
          bool recording_data = true;
          start = true;
          reel = false; 
          receivedChar = 0;
        }
      }
    

      if (receivedChar == 25)
      {
        Serial.write(25);
      }

      if (receivedChar == 21)
      {
        if(!reel)
        {
          start = false;
          reel = true;
          recording = false;

          overall = (duration - verystart - ((recordingMillis - 5000) * level + 1)) * 1.2;
          digitalWrite(DIR, LOW);
          verystart = millis();
          level = 0; 
          receivedChar = 0; 
        }
      }
    }

  currentMillis = millis();
  duration = millis(); 

  if(millis() - ping >= 30000)
  {
    Serial.write(23);
    ping = millis();
  }
  
  if(encoder.read() > 0 && !start && !reel)
  {
    digitalWrite(DIR,LOW);
    digitalWrite(PUL, HIGH);
    delayMicroseconds(3000);
    digitalWrite(PUL, LOW);
    delayMicroseconds(5000);
  }
  else if(start)
  {
    digitalWrite(DIR, HIGH);
  }
  else if(reel)
  {
    digitalWrite(DIR, LOW);
  }
  
  if(start)
  {

    if(!recording)
    {
      digitalWrite(PUL, HIGH);
      delayMicroseconds(SPEED);
      digitalWrite(PUL, LOW);
      delayMicroseconds(SPEED);
      position = encoder.read();
    }
    if  (
          ((position >= depth1 || (duration - verystart >= depthOneTime)) && level == 0) || 
          ((position >= depth2 || ((duration - verystart - recordingMillis) >= depthTwoTime)) && level == 1) || 
          ((position >= depth3 || ((duration - verystart - recordingMillis*2) >= depthTreeTime)) && level == 2) 
        ) 
    {
      if(!recording)
      {
        startMillis = millis();
        recording = true;
      }
      else
      {
        unsigned long diff = currentMillis - startMillis;
        if(diff >= recordingMillis)
        {
          level++;
          recording = false;
        }
      }     
    }
    if(level >= 3)
    {
      start = false;
      level = 0;
      reel = true;
      digitalWrite(DIR, LOW);
      overall = (duration - verystart - ((recordingMillis - 5000) * 3)) * 1.2;
      verystart = millis();
    }
  }

  if(reel)
  {
    digitalWrite(PUL, HIGH);
    delayMicroseconds(SPEED);
    digitalWrite(PUL, LOW);
    delayMicroseconds(SPEED);
    position = encoder.read();

    if (((duration - verystart) >= overall) || position <= 0)
    {
      reel = false;
      verystart = millis(); 
      Serial.write(24);
    }
    else
    {
      position = encoder.read();
      goto DONE;
    }
  }
DONE:
  {

  }
}

