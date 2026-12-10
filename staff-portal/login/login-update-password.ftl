<#import "template.ftl" as layout>

<@layout.registrationLayout bodyClass="openg2p-login" displayInfo=false displayMessage=false; section>
  <#if section == "form">
    <h2>Update your password</h2>

    <#if message?has_content>
      <p class="alert alert-${message.type}" role="alert">${kcSanitize(message.summary)?no_esc}</p>
    </#if>

    <form id="kc-update-password-form" action="${url.loginAction}" method="post">
      <label for="password-new">New Password</label>
      <input id="password-new" name="password-new" type="password" autocomplete="new-password" autofocus required>

      <label for="password-confirm">Confirm Password</label>
      <input id="password-confirm" name="password-confirm" type="password" autocomplete="new-password" required>

      <#if messagesPerField.existsError('password','password-confirm')>
        <p class="field-error">${kcSanitize(messagesPerField.getFirstError('password','password-confirm'))?no_esc}</p>
      </#if>

      <button type="submit" class="submit">Update Password</button>
    </form>
  </#if>
</@layout.registrationLayout>
