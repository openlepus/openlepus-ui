///|
/// Browser primitives for standalone static pages with no stream runtime.
/// The product supplies field IDs, form actions and transport callbacks.
pub let compact : String =
  #|const view = {
  #|  lang(code) { document.documentElement.lang = code; },
  #|  mount(id, source) { document.getElementById(id).replaceChildren(document.getElementById(source).content); },
  #|  text(id, value) {
  #|    const node = document.getElementById(id);
  #|    if (node.textContent !== value) node.textContent = value;
  #|  },
  #|  input(id) {
  #|    const el = document.getElementById(id);
  #|    return el.type === 'checkbox' ? String(+el.checked) : el.value;
  #|  },
  #|  value(id, value) {
  #|    const el = document.getElementById(id);
  #|    if (el.type === 'checkbox') el.checked = value !== '0';
  #|    else el.value = value;
  #|  },
  #|  set(id, key, value) { document.getElementById(id)[key] = value; },
  #|  get(id, key) { return document.getElementById(id)[key]; },
  #|  hideLabel(id, hidden) { document.getElementById(id).parentElement.hidden = hidden; },
  #|  toggle(id, name, on) { document.getElementById(id).toggleAttribute(name, on); },
  #|  active(id, on) { document.getElementById(id).classList.toggle('active', on); },
  #|  center(id) { document.getElementById(id).scrollIntoView({block:'center'}); },
  #|  disable(selector, disabled) { document.querySelectorAll(selector).forEach(el => el.disabled = disabled); },
  #|  indicator(id, on, label) {
  #|    const node = document.getElementById(id);
  #|    node.firstElementChild.classList.toggle('up', !!on);
  #|    node.lastElementChild.textContent = label;
  #|  },
  #|  press(key, selected) {
  #|    document.querySelectorAll('[data-'+key+']').forEach(el => el.setAttribute('aria-pressed', +el.dataset[key] === selected));
  #|  },
  #|  selected(key) { return +document.querySelector('[data-'+key+'][aria-pressed=true]').dataset[key]; },
  #|  choices(key, action) { document.querySelectorAll('[data-'+key+']').forEach(el => el.onclick = () => action(+el.dataset[key])); },
  #|  on(id, type, action) {
  #|    document.getElementById(id)['on'+type] = e => {
  #|      if (type === 'submit') e.preventDefault();
  #|      action(e.target.id);
  #|    };
  #|  },
  #|  table(id, rows, template, empty, mark) {
  #|    const body = document.getElementById(id);
  #|    const blank = !rows.length && !!empty;
  #|    if (body.hasAttribute('data-empty') !== blank) {
  #|      body.replaceChildren();
  #|      body.toggleAttribute('data-empty', blank);
  #|    }
  #|    if (blank) rows = [[empty]];
  #|    const source = document.getElementById(blank ? 'empty-row' : template);
  #|    while (body.rows.length > rows.length) body.lastElementChild.remove();
  #|    rows.forEach((cells, i) => {
  #|      const row = body.rows[i] ?? body.appendChild(source.content.firstElementChild.cloneNode(true));
  #|      cells.forEach((value, j) => {
  #|        const cell = row.cells[j].firstElementChild ?? row.cells[j];
  #|        if (cell.textContent !== value) cell.textContent = value;
  #|        if (mark && j) cell.dataset.mode = value;
  #|      });
  #|    });
  #|  }
  #|};
