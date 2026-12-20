/*
 * Public configuration only. Never put private API keys or payment secrets here.
 * Update SUPABASE_URL and SUPABASE_ANON_KEY after creating your Supabase project.
 */
window.TVG_CONFIG = {
  business: {
    name: "The Virtual Garage",
    phone: "074 064 8577",
    phoneInternational: "+27 74 064 8577",
    secondaryPhone: "065 159 2779",
    email: "thevirtualgarage20@gmail.com",
    address: "4 Marais Street, Goodwood, Cape Town, Western Cape, South Africa, 7460",
    tradingHours: "Monday – Friday, 08:00 – 16:00",
    facebook: "https://www.facebook.com/ThevirtualgarageWC/"
  },
  currency: "ZAR",
  bookingDepositCents: 500000,
  supabase: {
    url: "https://supabase.com/dashboard/project/eomcnjvncwinnsbhqclg/database/schemas",
    anonKey: "sb_publishable_nVAGyyBt3iDAxdKA0Do3DQ_FdWvR4y5"
  },
  // Example: "https://YOUR-PROJECT.supabase.co/functions/v1"
  functionsUrl: "https://supabase.com/dashboard/project/eomcnjvncwinnsbhqclg/database/schemas/functions/v1",
  // Paste the deployed Google Apps Script Web App URL here after setup.
  quoteEmailWebAppUrl: "https://script.google.com/macros/s/AKfycbw8JboNgoCHJrv58FtO5chzK1EDtyuIwVUR0VNMvYTVKGhJ16uQpVwp5Pmm2ncIsulH/exec",
  // Gallery images can be added to assets/images/gallery and listed here.
  gallery: [],
  // Used only when the backend is not configured. Demo items are visibly marked.
  demoVehicles: [
    { id:"ford-cortina", make:"Ford", model:"Cortina", years:"Classic models", image:"assets/images/vehicles/ford-cortina.jpg", xray:"assets/images/xray/ford-cortina-top.png", xrayNote:"Supplied Ford Cortina overhead technical drawing.", parts:["Front seats","Rear seats","Front door cards","Rear door cards","Headliner","Carpets","Dashboard cover","Boot lining"] },
    { id:"ford-xr6", make:"Ford", model:"XR6", years:"Selected generations", image:"assets/images/vehicles/ford-xr6.jpg", xray:"", xrayNote:"An XR6-specific top-view drawing was not included in the supplied image pack. This is an illustrative selector until one is supplied.", parts:["Front seats","Rear seats","Door cards","Headliner","Carpets","Gear boot","Centre console"] },
    { id:"vw-golf", make:"Volkswagen", model:"Golf", years:"Selected generations", image:"assets/images/vehicles/vw-golf.jpg", xray:"assets/images/xray/vw-golf-top.png", xrayNote:"Supplied Volkswagen Golf overhead technical drawing.", parts:["Front seats","Rear seats","Door cards","Headliner","Carpets","Gear boot"] },
    { id:"bmw-3-series", make:"BMW", model:"3 Series", years:"Selected generations", image:"assets/images/vehicles/bmw-3-series.jpg", xray:"assets/images/xray/bmw-3-series-top.png", xrayNote:"Supplied BMW 3 Series overhead technical drawing.", parts:["Front seats","Rear seats","Door cards","Headliner","Carpets","Dashboard cover"] }
  ]
};
