const express = require("express");
const path = require("path");

const app = express();
const PORT = 3000;
const BACKEND_URL = process.env.BACKEND_URL || "http://backend:5000";

app.use(express.urlencoded({ extended: true }));
app.use(express.json());
app.use(express.static(path.join(__dirname, "public")));

app.post("/submit-form", async (req, res) => {
  try {
    const response = await fetch(`${BACKEND_URL}/submit`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(req.body),
    });

    const result = await response.json();
    if (!response.ok) {
      return res.status(response.status).send(`<h3>Error: ${result.error}</h3><a href="/">Go Back</a>`);
    }

    res.send(`<h3>${result.message}</h3><a href="/">Submit Another</a>`);
  } catch (err) {
    res.status(500).send(`<h3>Failed to connect to Flask backend: ${err.message}</h3><a href="/">Go Back</a>`);
  }
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Frontend running on http://0.0.0:${PORT}`);
});
