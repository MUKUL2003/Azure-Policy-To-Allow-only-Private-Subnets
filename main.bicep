targetScope = 'subscription'

// ─── Parameters ───────────────────────────────────────────────────────────────

@description('Effect of the policy - Audit, Deny or Disabled')
@allowed([
  'Audit'
  'Deny'
  'Disabled'
])
param effect string

@description('Display name of the policy definition')
param policyName string

@description('Description of the policy')
param policyDescription string

// ─── Load Policy Rule from JSON ───────────────────────────────────────────────

var policyRule = loadJsonContent('policy-rule.json')

// ─── Policy Definition ────────────────────────────────────────────────────────

resource policyDefinition 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: policyName
  properties: {
    displayName: policyName
    description: policyDescription
    policyType: 'Custom'
    mode: 'All'
    parameters: {
      effect: {
        type: 'String'
        allowedValues: [
          'Audit'
          'Deny'
          'Disabled'
        ]
        defaultValue: 'Audit'
        metadata: {
          displayName: 'Effect'
          description: 'The effect determines what happens when the policy rule is evaluated to match'
        }
      }
    }
    policyRule: policyRule
  }
}

// ─── Policy Assignment ────────────────────────────────────────────────────────

resource policyAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = {
  name: '${policyName}-assignment'
  properties: {
    displayName: '${policyName} Assignment'
    policyDefinitionId: policyDefinition.id
    parameters: {
      effect: {
        value: effect
      }
    }
  }
}
