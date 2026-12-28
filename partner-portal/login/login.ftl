<#import "template.ftl" as layout>

<@layout.registrationLayout bodyClass="openg2p-login" displayInfo=false displayMessage=!messagesPerField.existsError('username','password'); section>
  <#if section == "header">
    Log in to your account
  <#elseif section == "form">
    <#if messagesPerField.existsError('username','password')>
      <p class="alert alert-error" role="alert">${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}</p>
    </#if>

    <form id="kc-form-login" action="${url.loginAction}" method="post">
      <#-- Re-authentication already knows the user and asks for the password only. -->
      <#if !usernameHidden??>
        <label for="username"><#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if></label>
        <input id="username" name="username" type="text" value="${(login.username!'')}" autocomplete="username" autofocus required>
      </#if>

      <label for="password">Password</label>
      <div class="password">
        <input id="password" name="password" type="password" placeholder="••••••••" autocomplete="current-password" required <#if usernameHidden??>autofocus</#if>>
        <button type="button" id="toggle-password" aria-label="Show password" aria-pressed="false">
          <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>
          </svg>
        </button>
      </div>

      <div class="options">
        <#if realm.rememberMe && !usernameHidden??>
          <label class="remember">
            <input id="rememberMe" name="rememberMe" type="checkbox" <#if login.rememberMe??>checked</#if>>
            Remember me
          </label>
        </#if>
        <#if realm.resetPasswordAllowed>
          <a href="${url.loginResetCredentialsUrl}">${msg("doForgotPassword")}</a>
        </#if>
      </div>

      <input type="hidden" name="credentialId" <#if auth.selectedCredential?has_content>value="${auth.selectedCredential}"</#if>>
      <button type="submit" class="submit">Log In</button>
    </form>

    <script>
      (function () {
        var button = document.getElementById('toggle-password');
        var input = document.getElementById('password');
        button.addEventListener('click', function () {
          var show = input.type === 'password';
          input.type = show ? 'text' : 'password';
          button.setAttribute('aria-pressed', String(show));
          button.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
        });
      })();
    </script>
  <#elseif section == "socialProviders">
    <#if realm.password && social.providers??>
      <div class="providers">
        <p>${msg("identity-provider-login-label")}</p>
        <#list social.providers as p>
          <a id="social-${p.alias}" href="${p.loginUrl}">${p.displayName!}</a>
        </#list>
      </div>
    </#if>
  </#if>
</@layout.registrationLayout>
