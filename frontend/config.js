const ISLANDORA_PRODUCTION_HOST = window.location.hostname === "islandora.pages.dev";

window.APP_CONFIG = {
  APP_NAME: "Islandora",

  API_BASE_URL: ISLANDORA_PRODUCTION_HOST
    ? "https://islandora-api.mdrakibulislam68072211.workers.dev"
    : "https://islandora-staging-api.mdrakibulislam68072211.workers.dev",

  REFERRAL_API_URL: ISLANDORA_PRODUCTION_HOST
    ? "https://islandora-referral-api.mdrakibulislam68072211.workers.dev"
    : "https://islandora-staging-referral-api.mdrakibulislam68072211.workers.dev",

  FIREBASE: {
    apiKey: "AIzaSyByOdbroiBMxmYcKwEQohbdoM2jhTNyRLE",
    authDomain: "islandora-c1f7b.firebaseapp.com",
    projectId: "islandora-c1f7b",
    storageBucket: "islandora-c1f7b.firebasestorage.app",
    messagingSenderId: "652739048171",
    appId: "1:652739048171:web:ce730c968742de0397c4ae",
    measurementId: "G-9XT0X4XDKQ"
  },

  TELEGRAM: {
    BOT_USERNAME: "Islandora_Bot"
  },

  SETTINGS: {
    DEFAULT_LANGUAGE: "en",
    CURRENCY_NAME: "Coins",
    GEM_NAME: "Gems",
    PREVIEW_MODE: false
  }
};
