# Google Apps Script email setup — The Virtual Garage

This service sends website enquiries and quote requests from the Google account that owns the script. Use **tvgawebmailer@gmail.com** for every step below. The receiving address is currently set to **thevirtualgarage20@gmail.com** in `Code.gs`.

## 1. Create the script

1. Sign in to `tvgawebmailer@gmail.com` in your browser.
2. Open https://script.google.com/home/start
3. Create a **New project** and name it `The Virtual Garage Quote Mailer`.
4. Open the `Code.gs` file in this folder, copy all its contents, and replace the starter code in the Apps Script editor.
5. In Apps Script, click **Project Settings** (gear icon), enable **Show "appsscript.json" manifest file in editor** if it is not already shown.
6. Open `appsscript.json` and replace its contents with the manifest supplied in this folder.
7. Save the project.

## 2. Authorise the Gmail account once

1. In the function dropdown at the top, choose `authorizeGmail`.
2. Click **Run**.
3. When Google asks for permission, choose `tvgawebmailer@gmail.com`.
4. Review the permission and click **Allow**. This authorises the script to send mail as the account that owns it. No password is shared with the website.
5. If Google displays an "app isn't verified" warning, this is expected for your own unpublished script: click **Advanced**, then **Go to The Virtual Garage Quote Mailer (unsafe)**, and continue only after checking that you are in the script project you just created.

## 3. Deploy the email service

1. Click **Deploy → New deployment**.
2. Click the gear beside "Select type" and choose **Web app**.
3. Set **Execute as** to **Me (tvgawebmailer@gmail.com)**.
4. Set **Who has access** to **Anyone**. This is needed so customers who are not signed into Google can submit the public website form. The script only exposes the email submission endpoint; do not add passwords or secret keys to the website.
5. Click **Deploy** and approve any additional Google prompt.
6. Copy the **Web app URL**. It should begin `https://script.google.com/macros/s/` and end in `/exec`.

## 4. Connect it to the website

1. Open `assets/js/config.js` in the website folder.
2. Find `quoteEmailWebAppUrl`.
3. Replace `PASTE_GOOGLE_APPS_SCRIPT_WEB_APP_URL_HERE` with the full Web app URL you copied. Keep the URL inside the quotation marks.
4. Save the file and upload the updated website folder to GitHub Pages.

## 5. Test before launch

1. Open the published website, add a part to the quote cart, and choose **Request a quote**.
2. Fill in the name, email, telephone and message fields, then submit.
3. Check the inbox of `thevirtualgarage20@gmail.com` for a message titled `QUOTE REQUEST: Website quote request`.
4. Check Spam if it does not arrive. Replying to the message should address the customer's email because the customer's address is set as `Reply-To`.

## Important notes

- The sender is the Google account that owns and deploys the script: `tvgawebmailer@gmail.com`.
- The website does not open Gmail or show an editable email composition window.
- Customer details and the quote cart are included in the email. Prices remain "Price on request" because the current catalogue has no verified prices.
- The browser submits in a hidden frame. It cannot reliably read Google's final mail-delivery result, so the website's confirmation means the request was submitted to the service, not proof of inbox delivery. Test the first request yourself.
- Keep the Apps Script project private to your own Google account. Never publish passwords, OAuth tokens or other account credentials in the GitHub repository.
- This is a lightweight quote-request service, not an online payment, order-management or booking backend. Public endpoints can still attract spam; review incoming mail and Google Apps Script quotas periodically.
- If you change the Apps Script deployment later, update the URL in `config.js` if Google gives you a new deployment URL.
