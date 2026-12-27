try {
  await instantiate("main");
} catch (error) {
  const meta = key => document.getElementsByName("ui-error-" + key)[0]?.content;
  const target = document.getElementById(meta("target"));
  const status = document.getElementById(meta("status"));
  if (target) target.textContent = meta("message") ?? "";
  if (status) status.dataset.state = "unavailable";
  throw error;
}
