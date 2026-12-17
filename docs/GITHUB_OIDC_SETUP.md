# GitHub Actions OIDC Setup

The deployment workflow uses GitHub OpenID Connect (OIDC) so it does not need long-lived AWS access keys.

## GitHub repository configuration

Add these repository variables under **Settings → Secrets and variables → Actions → Variables**:

- `AWS_REGION`: for example, `ap-south-1`
- `ECR_REPOSITORY`: ECR repository name created by Terraform
- `ECS_CLUSTER`: ECS cluster name created by Terraform
- `ECS_SERVICE`: ECS service name created by Terraform
- `ECS_CONTAINER_NAME`: `order-api`
- `SONAR_ORGANIZATION`: SonarCloud organization key (optional)
- `SONAR_PROJECT_KEY`: SonarCloud project key (optional)

Add these repository secrets under **Settings → Secrets and variables → Actions → Secrets**:

- `AWS_ROLE_TO_ASSUME`: IAM role ARN trusted by GitHub OIDC
- `SONAR_TOKEN`: SonarCloud token (optional)

## AWS IAM OIDC provider and role

Create an IAM OIDC identity provider for:

- Provider URL: `https://token.actions.githubusercontent.com`
- Audience: `sts.amazonaws.com`

Create an IAM role with a trust policy restricted to this repository and the main branch. Replace the account/repository values for your AWS account:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:iamshubham2001/aws-order-management-system:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

Attach only the permissions needed to push to the project's ECR repository and update the named ECS service/task definition. Do not grant administrator access.

## Manual deployment protection

The workflow is started from **Actions → Deploy to ECS (manual) → Run workflow**. The boolean confirmation defaults to false. Selecting true can push an image to ECR and deploy to ECS, which may incur AWS charges. Do not run it unless the AWS infrastructure already exists and deployment is intended.
