NODE_IMAGE ?= docker.io/library/node:22-bookworm-slim
PORT ?= 8080

# Expose only the inputs the site needs. Dependencies live in the disposable container.
INPUTS := package.json package-lock.json eleventy.config.js notes-src index.html style.css favicon.ico CNAME
RUN = podman run --rm --userns=keep-id --cap-drop=all --security-opt=no-new-privileges \
	--env HOME=/tmp --workdir /site --tmpfs /site:rw,exec,mode=1777 \
	$(foreach input,$(INPUTS),-v "$(CURDIR)/$(input):/site/$(input):ro,z") \
	-v "$(CURDIR)/_site:/site/_site:rw,z"

.PHONY: build serve
build: | _site
	$(RUN) $(NODE_IMAGE) sh -ec 'npm ci --ignore-scripts && npm run build'

serve: | _site
	$(RUN) -p 127.0.0.1:$(PORT):8080 $(NODE_IMAGE) sh -ec 'npm ci --ignore-scripts && npm start -- --port=8080'

_site:
	mkdir -p "$@"
