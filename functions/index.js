const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

// Quando um documento novo for criado na coleção "news"
exports.sendNewsNotification = functions.firestore
    .document("news/{newsId}")
    .onCreate(async (snap) => {
      const news = snap.data();

      const topic = news.topic; // Ex: "esportes", "politica", "ciencia", "ti"
      const title = news.title || "Nova notícia!";
      const body = news.body || "Confira agora mesmo!";

      const message = {
        notification: {title, body},
        topic: topic, // envia para todos que estão inscritos nesse tópico
      };

      try {
        await admin.messaging().send(message);
        console.log(`✅ Notificação enviada para o tópico: ${topic}`);
      } catch (error) {
        console.error("❌ Erro ao enviar notificação:", error);
      }
    });
