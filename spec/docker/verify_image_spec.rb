require "json"
require "open3"
require "tmpdir"

describe "the Docker image verifier" do
  let(:image) { "registry.example/huginn@sha256:#{"a" * 64}" }

  def verify_image(metadata, reference)
    Dir.mktmpdir("huginn-image-verifier") do |directory|
      docker = File.join(directory, "docker")
      File.write(docker, "#!/bin/sh\nprintf '%s' \"$IMAGE_METADATA\"\n")
      File.chmod(0o755, docker)

      script = File.expand_path("../../docker/scripts/verify-image", __dir__)
      Open3.capture2e(
        { "PATH" => "#{directory}:#{ENV.fetch('PATH')}", "IMAGE_METADATA" => metadata.to_json },
        "bash", script, reference
      )
    end
  end

  let(:metadata) do
    platforms = %w[linux/amd64 linux/arm64]
    {
      sbom: platforms.to_h { |platform| [platform, { SPDX: { spdxVersion: "SPDX-2.3", packages: [{}] } }] },
      provenance: platforms.to_h { |platform| [platform, { SLSA: { buildDefinition: {} } }] }
    }
  end

  it "requires an immutable image reference" do
    output, status = verify_image(metadata, "registry.example/huginn:master")

    expect(status).not_to be_success
    expect(output).to include("pinned by digest")
  end

  it "accepts images with an SBOM and provenance for both architectures" do
    output, status = verify_image(metadata, image)

    expect(status).to be_success, output
    expect(output).to include("linux/amd64", "linux/arm64")
  end

  it "rejects an image with an SBOM for only one architecture" do
    metadata[:sbom].delete("linux/arm64")
    output, status = verify_image(metadata, image)

    expect(status).not_to be_success
    expect(output).to include("Missing SBOM or provenance for #{image} linux/arm64")
  end
end
