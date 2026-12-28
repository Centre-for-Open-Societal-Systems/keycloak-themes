<#-- OAN Ethiopia partner portal. The page around the card is here; each page supplies the card's content. -->
<#macro registrationLayout bodyClass="" displayInfo=false displayMessage=true displayRequiredFields=false displayWide=false showAnotherWayIfPresent=true>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="robots" content="noindex, nofollow">
  <title>Partner Sign In | OpenAgriNet Ethiopia</title>
  <link rel="icon" href="${url.resourcesPath}/img/arti-icon.png" type="image/png">
  <#if properties.styles?has_content>
    <#list properties.styles?split(' ') as style>
      <link rel="stylesheet" href="${url.resourcesPath}/${style}">
    </#list>
  </#if>
</head>
<body class="${bodyClass}">
  <main>
    <section class="intro">
      <div class="ministry">
        <span class="seal" aria-hidden="true">
          <svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M2 22 16 8"/>
            <path d="M3.47 12.53 5 11l1.53 1.53a3.5 3.5 0 0 1 0 4.94L5 19l-1.53-1.53a3.5 3.5 0 0 1 0-4.94Z"/>
            <path d="M7.47 8.53 9 7l1.53 1.53a3.5 3.5 0 0 1 0 4.94L9 15l-1.53-1.53a3.5 3.5 0 0 1 0-4.94Z"/>
            <path d="M11.47 4.53 13 3l1.53 1.53a3.5 3.5 0 0 1 0 4.94L13 11l-1.53-1.53a3.5 3.5 0 0 1 0-4.94Z"/>
            <path d="M20 2h2v2a4 4 0 0 1-4 4h-2V6a4 4 0 0 1 4-4Z"/>
          </svg>
        </span>
        <div>
          <p class="ministry-name">Ministry of Agriculture</p>
          <p class="ministry-country">Federal Democratic Republic of Ethiopia</p>
        </div>
      </div>

      <h1>Welcome to OpenAgriNet Ethiopia</h1>

      <div class="about">
        <p class="portal">OpenAgriNet — Partner Consent Portal</p>
        <p class="tagline">Your gateway to access OAN modules and functionality.</p>
      </div>

      <p class="official">
        <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M20 13c0 5-3.5 7.5-8 9-4.5-1.5-8-4-8-9V5l8-3 8 3Z"/><path d="m9 12 2 2 4-4"/>
        </svg>
        Official Portal - Secure Access
      </p>
    </section>

    <section class="signin">
      <div class="signin-box">
        <span class="badge">Partner Sign-In</span>
        <div class="card">
          <div class="brand">
            <img src="${url.resourcesPath}/img/arti-logo.png" alt="Ethiopian Agricultural and Rural Transformation Institute (ARTI)" width="300" height="109">
          </div>

          <#if realm.internationalizationEnabled && locale.supported?size gt 1>
            <nav class="locales" aria-label="${msg("languages")}">
              <#list locale.supported as l>
                <a href="${l.url}"<#if l.label == locale.current> aria-current="true"</#if>>${l.label}</a>
              </#list>
            </nav>
          </#if>

          <#-- The page's title: this theme's pages and Keycloak's own both supply it here. -->
          <#assign header><#nested "header"></#assign>
          <#if header?markup_string?trim?has_content><h2>${header}</h2></#if>

          <#-- Who is signing in, on the steps after the username has been given. -->
          <#if auth?has_content && auth.showUsername() && !auth.showResetCredentials()>
            <#nested "show-username">
            <p class="attempted">
              <span>${auth.attemptedUsername}</span>
              <a href="${url.loginRestartFlowUrl}">${msg("restartLoginTooltip")}</a>
            </p>
          </#if>

          <#-- App-initiated actions do not warn about having to complete the action during login. -->
          <#if displayMessage && message?has_content && (message.type != 'warning' || !isAppInitiatedAction??)>
            <p class="alert alert-${message.type}" role="alert">${kcSanitize(message.summary)?no_esc}</p>
          </#if>

          <#nested "form">

          <#if auth?has_content && auth.showTryAnotherWayLink()>
            <form class="another-way" action="${url.loginAction}" method="post">
              <button type="submit" name="tryAnotherWay" value="on">${msg("doTryAnotherWay")}</button>
            </form>
          </#if>

          <#nested "socialProviders">

          <#if displayInfo><div class="info"><#nested "info"></div></#if>

          <p class="powered">Powered by OAN</p>
        </div>
      </div>
    </section>
  </main>
</body>
</html>
</#macro>
