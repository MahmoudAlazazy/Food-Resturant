'use strict';

/** Swagger UI page, loaded from a CDN so the service stays dependency light. */
const docsPage = `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <title>Madar Food API</title>
    <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5/swagger-ui.css" />
  </head>
  <body>
    <div id="swagger"></div>
    <script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
    <script>
      window.onload = () => {
        window.SwaggerUIBundle({ url: './docs.json', dom_id: '#swagger' });
      };
    </script>
  </body>
</html>`;

module.exports = docsPage;
