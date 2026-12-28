<#import "template.ftl" as layout>

<@layout.registrationLayout bodyClass="openg2p-login" displayInfo=false displayMessage=false; section>
  <#if section == "form">
    <h2>Log in to your account</h2>

    <#if message?has_content>
      <p class="alert alert-${message.type}" role="alert">${kcSanitize(message.summary)?no_esc}</p>
    <#elseif messagesPerField.existsError('username','password')>
      <p class="alert alert-error" role="alert">${kcSanitize(messagesPerField.getFirstError('username','password'))?no_esc}</p>
    </#if>

    <form id="kc-form-login" action="${url.loginAction}" method="post">
      <label for="username"><#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if></label>
      <input id="username" name="username" type="text" value="${(login.username!'')}" autocomplete="username" autofocus required>

      <label for="password">Password</label>
      <div class="password">
        <input id="password" name="password" type="password" placeholder="••••••••" autocomplete="current-password" required>
        <button type="button" id="toggle-password" aria-label="Show password" aria-pressed="false">
          <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>
          </svg>
        </button>
      </div>

      <div class="options">
        <#if realm.rememberMe>
          <label class="remember">
            <input id="rememberMe" name="rememberMe" type="checkbox" <#if login.rememberMe??>checked</#if>>
            Remember me
          </label>
        </#if>
        <#if realm.resetPasswordAllowed>
          <a href="${url.loginResetCredentialsUrl}">${msg("doForgotPassword")}</a>
        </#if>
      </div>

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
  </#if>
</@layout.registrationLayout>
