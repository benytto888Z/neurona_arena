

    await _tts.speakAndWait("Ils sont venus pour gagner ...:");
    await Future.delayed(const Duration(milliseconds: 500)); // pause marquée
    await _tts.speakAndWait("$namesText.");
    await Future.delayed(const Duration(milliseconds: 500)); // pause marquée
    await _tts.speakAndWait("Bienvenue dans neurona arena.");
    await Future.delayed(const Duration(milliseconds: 800)); // pause marquée
    await _tts.speakAndWait("Qui est le plus cultivé et le plus rapide .!");
    await Future.delayed(const Duration(milliseconds: 500)); // pause marquée
    await _tts.speakAndWait("Appuyer un buzzer pour débuter la partie.");
    _announcementDone = true;


#include <Arduino.h>
#include <WiFi.h>
#include <WebSocketsServer.h>
#include <Wire.h>
#include <Adafruit_NeoPixel.h>
#include <Adafruit_PCF8574.h>
#include <ArduinoJson.h>   // Pour faciliter la construction / parsing JSON

// =========================================================
// CONFIGURATION WiFi en mode SoftAP
// =========================================================
const char* ssid = "amz_neurona";
const char* password = "12345678";
IPAddress local_ip(192, 168, 4, 1);
IPAddress gateway(192, 168, 4, 1);
IPAddress subnet(255, 255, 255, 0);

// =========================================================
// BROCHAGE
// =========================================================
const int buzzerPins[4] = { 16, 17, 18, 19 };  // INPUT_PULLUP
const int ledPins[4]   = { 4,  5,  12, 2 };   // OUTPUT

// WS2812 (LED strip) sur GPIO0 (modifiable selon votre câblage)
#define LED_PIN 0
#define NUM_LEDS 40
Adafruit_NeoPixel strip(NUM_LEDS, LED_PIN, NEO_GRB + NEO_KHZ800);

// Réponses tactiles joueurs 1 et 2 (directs ESP32)
int player1_pins[4] = { 32, 33, 25, 26 };
int player2_pins[4] = { 27, 14, 13, 15 };

// PCF8574 pour joueurs 3 et 4
Adafruit_PCF8574 pcf;
#define PCF8574_ADDR 0x20

// WebSocket
WebSocketsServer webSocket = WebSocketsServer(81);

// Variables globales
bool buzzerEnabled = true;
int currentPlayer = -1;  // -1 = aucun, 0..3 = joueur actif

// =========================================================
// SETUP
// =========================================================
void setup() {
  Serial.begin(115200);

  // Configuration du point d'accès WiFi
  WiFi.softAP(ssid, password);
  WiFi.softAPConfig(local_ip, gateway, subnet);
  Serial.print("Point d'accès créé : ");
  Serial.println(ssid);
  Serial.print("IP de l'ESP32 : ");
  Serial.println(WiFi.softAPIP());

  // Initialisation LED strip
  strip.begin();
  strip.show();  // éteint toutes les LEDs

  // Configuration des boutons buzzer et LEDs
  for (int i = 0; i < 4; i++) {
    pinMode(buzzerPins[i], INPUT_PULLUP);
    pinMode(ledPins[i], OUTPUT);
    digitalWrite(ledPins[i], LOW);
  }

  // Configuration des réponses tactiles directes
  for (int i = 0; i < 4; i++) {
    pinMode(player1_pins[i], INPUT);
    pinMode(player2_pins[i], INPUT);
  }

  // Initialisation PCF8574
  Wire.begin(21, 22);  // SDA=21, SCL=22
  if (!pcf.begin(PCF8574_ADDR, &Wire)) {
    Serial.println("PCF8574 non trouvé !");
    while (1) delay(100);
  }
  for (int i = 0; i < 8; i++) {
    pcf.pinMode(i, INPUT);
  }
  Serial.println("PCF8574 initialisé");

  // WebSocket
  webSocket.begin();
  webSocket.onEvent(webSocketEvent);

  Serial.println("Neurona Arena ESP32 prêt");
}

// =========================================================
// BOUCLE PRINCIPALE
// =========================================================
void loop() {
  webSocket.loop();

  // 1. Détection du buzzer (si autorisé)
  if (buzzerEnabled) {
    for (int i = 0; i < 4; i++) {
      if (digitalRead(buzzerPins[i]) == LOW) {
        currentPlayer = i;
        buzzerEnabled = false;

        digitalWrite(ledPins[i], HIGH);

        // Envoi d'un message JSON
        String msg = "{\"type\":\"buzzer_pressed\",\"player\":" + String(i + 1) + "}";
        webSocket.broadcastTXT(msg);
        Serial.println(msg);
        break;
      }
    }
  }

  // 2. Détection de la réponse du joueur actif
  if (!buzzerEnabled && currentPlayer != -1) {
    int pressedIndex = -1;  // 0 = A, 1 = B, 2 = C, 3 = D

    if (currentPlayer == 0) {  // Joueur 1
      for (int i = 0; i < 4; i++) {
        if (digitalRead(player1_pins[i]) == HIGH) {
          pressedIndex = i;
          break;
        }
      }
    } else if (currentPlayer == 1) {  // Joueur 2
      for (int i = 0; i < 4; i++) {
        if (digitalRead(player2_pins[i]) == HIGH) {
          pressedIndex = i;
          break;
        }
      }
    } else if (currentPlayer == 2 || currentPlayer == 3) {  // Joueurs 3 et 4 via PCF8574
      int offset = (currentPlayer == 2) ? 0 : 4;  // P3: broches 0-3, P4: broches 4-7
      for (int i = 0; i < 4; i++) {
        if (pcf.digitalRead(offset + i) == LOW) {
          pressedIndex = i;
          break;
        }
      }
    }

    if (pressedIndex != -1) {
      char choice = 'A' + pressedIndex;
      String msg = "{\"type\":\"answer\",\"player\":" + String(currentPlayer + 1) +
                   ",\"choice\":\"" + String(choice) + "\"}";
      webSocket.broadcastTXT(msg);
      Serial.println(msg);

      // Réinitialisation pour la prochaine question
      digitalWrite(ledPins[currentPlayer], LOW);
      currentPlayer = -1;
      buzzerEnabled = true;
    }
  }
}

// =========================================================
// GESTIONNAIRE D'ÉVÉNEMENTS WEBSOCKET
// =========================================================
void webSocketEvent(uint8_t num, WStype_t type, uint8_t* payload, size_t length) {
  switch (type) {
    case WStype_DISCONNECTED:
      Serial.printf("[%u] Déconnecté\n", num);
      break;

    case WStype_CONNECTED:
      Serial.printf("[%u] Connecté\n", num);
      Serial.println("connexion etablie avec flutter app");
      // Envoyer un message de bienvenue
      webSocket.sendTXT(num, "{\"type\":\"welcome\",\"message\":\"Connecté à ESP32\"}");
      break;

    case WStype_TEXT:
      String msg = String((char*)payload);
      Serial.println("Message reçu : " + msg);

      // Utilisation de ArduinoJson pour parser le message (optionnel, plus fiable)
      DynamicJsonDocument doc(256);
      DeserializationError error = deserializeJson(doc, payload);
      if (!error) {
        String type = doc["type"];
        if (type == "reset") {
          // Réinitialisation complète
          buzzerEnabled = true;
          currentPlayer = -1;
          for (int i = 0; i < 4; i++) {
            digitalWrite(ledPins[i], LOW);
          }
          strip.clear();
          strip.show();
        }
        else if (type == "enable_buzzer") {
          buzzerEnabled = true;
        }
        else if (type == "disable_buzzer") {
          buzzerEnabled = false;
        }
        else if (type == "ping") {
          webSocket.sendTXT(num, "{\"type\":\"pong\"}");
        }
      } else {
        // Fallback : si le message n'est pas du JSON, traiter comme une commande simple
        if (msg == "reset") {
          buzzerEnabled = true;
          currentPlayer = -1;
          for (int i = 0; i < 4; i++) digitalWrite(ledPins[i], LOW);
          strip.clear();
          strip.show();
        }
        else if (msg == "ping") {
          webSocket.sendTXT(num, "pong");
        }
      }
      break;
  }
}




Container(
            width: 50,
            height: 45,
            padding: EdgeInsets.symmetric(
              horizontal: r.paddingSM,
              vertical: r.paddingSM,
            ),
            decoration: BoxDecoration(
              color: config.roundBadgeColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  'Q',
                  style: AppStyles.style14PNormalGreyLy,
                ),
                Text(
                  '2/9',
                  style: AppStyles.style14PNormalGreyLy,
                ),
              ],
            ),
          ),




#include <Arduino.h>
#include <WiFi.h>
#include <WebSocketsServer.h>
#include <Wire.h>
#include <Adafruit_PCF8574.h>

// =========================================================
// CONFIGURATION WiFi SoftAP
// =========================================================
const char* ssid = "amz_neurona";
const char* password = "12345678";
IPAddress local_ip(192,168,4,1);
IPAddress gateway(192,168,4,1);
IPAddress subnet(255,255,255,0);

// =========================================================
// BROCHAGE
// =========================================================
const int buzzerPins[4] = { 16, 17, 18, 19 };   // INPUT_PULLUP
const int ledPins[4]   = { 4,  5,  12, 2 };    // OUTPUT (optionnel)

// Réponses tactiles joueurs 1 et 2 (directs ESP32)
int player1_pins[4] = { 32, 33, 25, 26 };
int player2_pins[4] = { 27, 14, 13, 15 };

// PCF8574 pour joueurs 3 et 4
Adafruit_PCF8574 pcf;
#define PCF8574_ADDR 0x20

// WebSocket
WebSocketsServer webSocket = WebSocketsServer(81);

// Variables globales
bool gameStarted = false;       // false = attente du premier buzzer, true = partie en cours
bool buzzerEnabled = true;      // autorisation de buzzer pendant le jeu
int currentPlayer = -1;         // joueur qui a buzzé (0..3)

// =========================================================
// SETUP
// =========================================================
void setup() {
  Serial.begin(115200);

  // WiFi SoftAP
  WiFi.softAP(ssid, password);
  WiFi.softAPConfig(local_ip, gateway, subnet);
  Serial.print("IP: ");
  Serial.println(WiFi.softAPIP());

  // Configuration buzzers et LEDs
  for (int i = 0; i < 4; i++) {
    pinMode(buzzerPins[i], INPUT_PULLUP);
    pinMode(ledPins[i], OUTPUT);
    digitalWrite(ledPins[i], LOW);
  }

  // Réponses directes
  for (int i = 0; i < 4; i++) {
    pinMode(player1_pins[i], INPUT);
    pinMode(player2_pins[i], INPUT);
  }

  // PCF8574
  Wire.begin(21, 22);
  if (!pcf.begin(PCF8574_ADDR, &Wire)) {
    Serial.println("PCF8574 non trouvé !");
    while (1) delay(100);
  }
  for (int i = 0; i < 8; i++) pcf.pinMode(i, INPUT);

  // WebSocket
  webSocket.begin();
  webSocket.onEvent(webSocketEvent);

  Serial.println("ESP32 prêt – en attente de enable_start_buzzer");
}

// =========================================================
// BOUCLE PRINCIPALE
// =========================================================
void loop() {
  webSocket.loop();

  if (!gameStarted) return; // attend le signal de début

  // 1. Détection du buzzer (si autorisé)
  if (buzzerEnabled) {
    for (int i = 0; i < 4; i++) {
      if (digitalRead(buzzerPins[i]) == LOW) {
        currentPlayer = i;
        buzzerEnabled = false;
        digitalWrite(ledPins[i], HIGH);
        String msg = "{\"type\":\"buzzer_pressed\",\"player\":" + String(i+1) + "}";
        webSocket.broadcastTXT(msg);
        Serial.println(msg);
        break;
      }
    }
  }

  // 2. Détection de la réponse du joueur actif
  if (!buzzerEnabled && currentPlayer != -1) {
    int pressedIndex = -1; // 0=A, 1=B, 2=C, 3=D

    if (currentPlayer == 0) { // Joueur 1
      for (int i = 0; i < 4; i++) {
        if (digitalRead(player1_pins[i]) == HIGH) {
          pressedIndex = i;
          break;
        }
      }
    } else if (currentPlayer == 1) { // Joueur 2
      for (int i = 0; i < 4; i++) {
        if (digitalRead(player2_pins[i]) == HIGH) {
          pressedIndex = i;
          break;
        }
      }
    } else if (currentPlayer == 2 || currentPlayer == 3) { // Joueurs 3,4 via PCF8574
      int offset = (currentPlayer == 2) ? 0 : 4;
      for (int i = 0; i < 4; i++) {
        if (pcf.digitalRead(offset + i) == LOW) {
          pressedIndex = i;
          break;
        }
      }
    }

    if (pressedIndex != -1) {
      char choice = 'A' + pressedIndex;
      String msg = "{\"type\":\"answer\",\"player\":" + String(currentPlayer+1) +
                   ",\"choice\":\"" + String(choice) + "\"}";
      webSocket.broadcastTXT(msg);
      Serial.println(msg);

      // Réinitialisation pour la prochaine question
      digitalWrite(ledPins[currentPlayer], LOW);
      currentPlayer = -1;
      buzzerEnabled = true;
    }
  }
}

// =========================================================
// GESTIONNAIRE WEBSOCKET
// =========================================================
void webSocketEvent(uint8_t num, WStype_t type, uint8_t* payload, size_t length) {
  switch (type) {
    case WStype_DISCONNECTED:
      Serial.printf("[%u] Déconnecté\n", num);
      break;

    case WStype_CONNECTED:
      Serial.printf("[%u] Connecté\n", num);
      gameStarted = false;
      buzzerEnabled = true;
      currentPlayer = -1;
      webSocket.sendTXT(num, "{\"type\":\"welcome\"}");
      break;

    case WStype_TEXT:
      String msg = String((char*)payload);
      Serial.println("Reçu: " + msg);

      if (msg == "enable_start_buzzer") {
        gameStarted = false;        // on attend le premier buzzer
        buzzerEnabled = true;
        currentPlayer = -1;
        webSocket.sendTXT(num, "{\"type\":\"start_buzzer_enabled\"}");
        Serial.println("Attente du premier buzzer...");
      }
      else if (msg == "game_start") {
        // Déjà géré par l'ESP32? On ne reçoit pas cette commande de Flutter.
        // C'est l'ESP32 qui l'envoie.
      }
      else if (msg == "reset") {
        gameStarted = false;
        buzzerEnabled = true;
        currentPlayer = -1;
        for (int i = 0; i < 4; i++) digitalWrite(ledPins[i], LOW);
      }
      else {
        // Si le message commence par "buzzer", on ignore (déjà traité)
        // Ici on pourrait gérer d'autres commandes.
      }
      break;
  }
}













Je veux créer un business rentable ; c'est à dire une application de soutien scolaire, primaire ,collège, lycée, université , enseignement professionnel , apprentissage de métier . Technologies:Backend laravel api ; admin panel pour professeur , répétiteur , formateur, coaching en responsive flutter mobile et web. Il faut avoir un superadmin . Le frontend sera aussi en responsive flutter mobile et web . La technologie webrtc sera utilisée pour live video entre enseignant- et enseigné .Nous aurons un whiteboard . Nous aurons un système de chat , un sysytème de calendrier et un système de gestion de tâche . Seul l'enseignant peut créer des tâches pour l'apprenant . La technologie webrtc sera presque un clone de zoom . Toues les interfaces doivent pouvoir réagir au changement de langues . Multilangue : fr,en,es,de.(4). Tu decouperas le développement de cette applicationen 30 étapes . Avant de commencer le développement faire moi des suggestions de rajout de fonctionnalités pour rendre cette appliquation unique et par dessus tout très rentable . Car nous avons constaté que la diaspora africaine en europe n'a pas souvent les moyens pour prendre des répétiteurs à leurs enfants . Nous voulons doc créer une platforme qui permettra aux familles en europe de trouver une main d'oeuvre béninoise , togolaise , ivoirien de professeur et coach , moins cher pour l'évolution de leurs enfants . Nous allons intégrer des systemes de paiement visa , paypal , mobile money pour les familles en afrique qui voudrais bien payer et faire profiter leurs enfants à distance. Tu mettras en place tout le systeme de commissions qui me reviendra pour quand les parents vont payer aux enseignants je puisse recevoir ma commission en tant que créateur de ce business . Dis moi comment faire pour rentabiliser , comment empêcher les enseignants de contourner notre platforme et voler les apprenants qui ce seront inscrits.Trace toute la chaine de rentabilité , le processus de déploiement marketing et communication ; un system automatisé de gestion efficace pour l'application soit bien rentable et très rentable. fournir les schémas de base de données et préparer un cahier des charges technique chiffré. Les parents auront la possibilité d'enregistrer les les videos sur leur propre ordinateur à volonté.Du côté de flutter on va plutot utiliser le state management getX. Il faudra gérer les traductions langues en meme temps que tu codes les interfaces . Il faut appliquer au fure et à mesure . Il faut gérer aussi la responsivité , l'adaptativté en même temps . Tu pourras utiliser flutter_screenutil: ^5.9.0 ou faire un classe dédiée . Nou aurons le theme dark et light.