const express = require("express");
const bodyParser = require("body-parser");
const dialogflow = require("@google-cloud/dialogflow");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(bodyParser.json());

// ⭐ YOUR DIALOGFLOW PROJECT ID
const projectId = "foodxchatbot-9jqi";

// ✅ DO NOT set key path here
// It will automatically use:
// export GOOGLE_APPLICATION_CREDENTIALS="/Users/soumithreddy/secure/key.json"

// create client (auto picks env variable)
const sessionClient = new dialogflow.SessionsClient();


// ================= ROOT TEST =================
app.get("/", (req, res) => {
  res.send("FoodX Chatbot Backend Running");
});


// ================= CHAT API =================
app.post("/chat", async (req, res) => {
  try {
    const userMessage = req.body.message;

    console.log("USER:", userMessage);

    const sessionPath =
      sessionClient.projectAgentSessionPath(
        projectId,
        "foodx-session"
      );

    const request = {
      session: sessionPath,
      queryInput: {
        text: {
          text: userMessage,
          languageCode: "en",
        },
      },
    };

    const responses = await sessionClient.detectIntent(request);
    const result = responses[0].queryResult;

    // ⭐ SAFE SERVICE EXTRACTION
    let serviceName = "";

    if (
      result.parameters &&
      result.parameters.fields &&
      result.parameters.fields.service_name
    ) {
      serviceName =
        result.parameters.fields.service_name.stringValue || "";
    }

    console.log("BOT:", result.fulfillmentText);
    console.log("SERVICE:", serviceName);

    res.json({
      reply: result.fulfillmentText || "No response",
      service: serviceName,
    });

  } catch (err) {
    console.error("ERROR:", err);

    res.json({
      reply: "⚠️ Chatbot error occurred",
      service: "",
    });
  }
});


// ================= START SERVER =================
app.listen(3000, () => {
  console.log("✅ FoodX Chatbot running on http://localhost:3000");
});