<#import "template.ftl" as layout>

<@layout.registrationLayout bodyClass="openg2p-login" displayInfo=false displayMessage=!messagesPerField.existsError('username'); section>
  <#if section == "header">
    Forgot your password
  <#elseif section == "form">
    <form id="kc-reset-password-form" action="${url.loginAction}" method="post">
      <label for="username"><#if !realm.loginWithEmailAllowed>${msg("username")}<#elseif !realm.registrationEmailAsUsername>${msg("usernameOrEmail")}<#else>${msg("email")}</#if></label>
      <input id="username" name="username" type="text" value="${(auth.attemptedUsername!'')}" autocomplete="username" autofocus required>

      <#if messagesPerField.existsError('username')>
        <p class="field-error">${kcSanitize(messagesPerField.getFirstError('username'))?no_esc}</p>
      </#if>

      <a class="back" href="${url.loginUrl}">&larr; Back to Login</a>

      <button type="submit" class="submit">Submit</button>
    </form>
  </#if>
</@layout.registrationLayout>
