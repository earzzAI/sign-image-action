# sign-image-action

Signs container images with [AWS Signer](https://docs.aws.amazon.com/signer/latest/developerguide/Welcome.html), using the [Notation](https://notaryproject.dev/) CLI and the AWS Signer plugin. Runs on Debian or Ubuntu runners, amd64 or arm64.

Sign images by digest, right after pushing them, so exactly what was pushed is signed. The job must already be logged in to the registry (e.g. with `aws-actions/amazon-ecr-login`); Notation uses that Docker login.

## Usage

```yaml
- name: Sign Docker images
  uses: earzzAI/sign-image-action@main
  with:
    signing-profile-arn: ${{ steps.signing.outputs.profile_arn }}
    role-to-assume: ${{ steps.signing.outputs.role_arn }}
    registry: ${{ steps.login-ecr.outputs.registry }}
    images: |
      my-image@${{ steps.build-image.outputs.digest }}
      my-image-lambda@${{ steps.build-lambda-image.outputs.digest }}
```

| Input | Required | Description |
| --- | --- | --- |
| `signing-profile-arn` | yes | ARN of the AWS Signer signing profile to sign with. |
| `registry` | yes | Registry of the images. |
| `images` | yes | Images to sign, one `<repository>@<digest>` per line. |
| `role-to-assume` | no | ARN of a role allowed to sign with the profile. If set, the action assumes it, replacing the job's AWS credentials for the rest of the job. If not, the job's current credentials must be allowed to sign (`signer:SignPayload`). |
| `aws-region` | no | AWS region. Defaults to the job's `AWS_REGION`, which `aws-actions/configure-aws-credentials` sets. |

The action fails if any image can't be signed. To report the failure in a later job instead of failing this one, give the step an `id` and `continue-on-error: true`, and read `steps.<id>.outcome`.

The action references the actions it uses by major version. Pin them in the calling repository's `actions.lock`, which also records actions used inside this one.

## Install only

`setup` installs Notation with the AWS Signer plugin, e.g. to verify signatures:

```yaml
- uses: earzzAI/sign-image-action/setup@main
- run: notation verify "$IMAGE"
```

`setup/install-notation.sh` downloads [AWS's installer](https://docs.aws.amazon.com/signer/latest/developerguide/image-signing-prerequisites.html) and checks its GPG signature against the fingerprint AWS publishes before installing it.
