# OpenLepus UI development

Read README.md, CONTRIBUTING.md, docs/architecture.md and docs/roadmap.md before editing. Inspect remotes, branch, index and untracked files. Preserve unrelated work. Check the private Roadmap and convert the matching draft when implementation starts.

Follow the review gates in CONTRIBUTING.md. Own routine implementation, tests and documentation within approved scope. Keep packages independent of product models. Preserve generated sources through reproducible generators. Test the CSS consumer in isolation and verify browser behavior for rendering changes. Avoid new dependencies where existing code suffices.

Use ignored .local/ for private experiments. Never publish a package or modify downstream products without authorization.

## Delivery

Track all milestones, dependencies and evidence in GitHub Project 7. Convert drafts in place. Use issue branches and focused pull requests. Review checks before squash merging verified changes. Follow the current GitHub milestone. Use isolated consumers for OpenLepus and Insight validation. Keep production dependency upgrades separate. Keep public APIs experimental pending maintainer review.

Verify offline locale fallback, first-render lang and dir, logical spacing, mixed-direction identifiers, accessible names, keyboard order and live updates in English, Simplified Chinese and Arabic.
