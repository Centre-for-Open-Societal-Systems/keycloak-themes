<#import "template.ftl" as layout>

<@layout.registrationLayout bodyClass="openg2p-login" displayInfo=false displayMessage=!messagesPerField.existsError('password','password-confirm'); section>
  <#if section == "header">
    Update your password
  <#elseif section == "form">
    <form id="kc-update-password-form" action="${url.loginAction}" method="post">
      <label for="password-new">New Password</label>
      <input id="password-new" name="password-new" type="password" autocomplete="new-password" autofocus required>

      <label for="password-confirm">Confirm Password</label>
      <input id="password-confirm" name="password-confirm" type="password" autocomplete="new-password" required>

      <#if messagesPerField.existsError('password','password-confirm')>
        <p class="field-error">${kcSanitize(messagesPerField.getFirstError('password','password-confirm'))?no_esc}</p>
      </#if>

      <div class="options">
        <label class="remember">
          <input type="checkbox" id="logout-sessions" name="logout-sessions" value="on" checked>
          ${msg("logoutOtherSessions")}
        </label>
      </div>

      <button type="submit" class="submit">Update Password</button>
    </form>
  </#if>
</@layout.registrationLayout>
