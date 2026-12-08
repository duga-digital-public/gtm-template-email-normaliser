___INFO___

{
  "type": "MACRO",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Email Normaliser",
  "description": "Trims, lowercases, and strips dots from the local-part of gmail.com/googlemail.com addresses.",
  "containerContexts": [
    "SERVER"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "TEXT",
    "name": "email",
    "displayName": "Email address",
    "simpleValueType": true,
    "help": "The raw email address to normalise, e.g. {{ed - user_data.email_address}}"
  }
]


___SANDBOXED_JS_FOR_SERVER___

function isAlreadyHashed(input) {
  return input && (input.toString().match('^[A-Fa-f0-9]{64}$') != null);
}

function normaliseEmail(input) {
  if (input == null || isAlreadyHashed(input)) return input;
  var str = input.toString().trim().toLowerCase();
  var atIndex = str.indexOf('@');
  if (atIndex > 0) {
    var localPart = str.substring(0, atIndex);
    var domain = str.substring(atIndex + 1);
    if (domain === 'gmail.com' || domain === 'googlemail.com') {
      localPart = localPart.split('.').join('');
    }
    str = localPart + '@' + domain;
  }
  return str;
}

return normaliseEmail(data.email);


___TESTS___

scenarios:
- name: Strips dots from a gmail_dot_com local-part
  code: |-
    const mockData = {email: 'j.o.e.smith@gmail.com'};
    assertThat(runCode(mockData)).isEqualTo('joesmith@gmail.com');
- name: Strips dots from a googlemail_dot_com local-part
  code: |-
    const mockData = {email: 'j.doe@googlemail.com'};
    assertThat(runCode(mockData)).isEqualTo('jdoe@googlemail.com');
- name: Leaves dots untouched for non-Gmail domains
  code: |-
    const mockData = {email: 'j.doe@outlook.com'};
    assertThat(runCode(mockData)).isEqualTo('j.doe@outlook.com');
- name: Trims and lowercases regardless of domain
  code: |-
    const mockData = {email: '  John.Doe@Example.com  '};
    assertThat(runCode(mockData)).isEqualTo('john.doe@example.com');
- name: Passes through an already-hashed value unchanged
  code: |-
    const mockData = {email: '973dfe463ec85785f5f95af5ba3906eedb2d931c24e69824a89ea65dba4e813b'};
    assertThat(runCode(mockData)).isEqualTo('973dfe463ec85785f5f95af5ba3906eedb2d931c24e69824a89ea65dba4e813b');
- name: Returns null/empty as-is
  code: |-
    const mockData = {email: ''};
    assertThat(runCode(mockData)).isEqualTo('');


___NOTES___

Import this template, create one instance (e.g. "vjs - Normalised Email") with Input Variable {{ed - user_data.email_address}}, then:
- Point the "sha256 Hasher" variable's input at {{vjs - Normalised Email}} instead of the raw event-data variable.
- Point the "re table - hashed email" RegEx Table's Input Variable (and its default value) at {{vjs - Normalised Email}} too, so the already-hashed passthrough check still works correctly.
- Apply the identical normalization on the write side (fs_doc_writer.tpl currently hashes the raw email with no trim/lowercase/dot-stripping — see line ~358) so the stored document hash matches what this lookup produces.
