export const view = {
  lang(code) { document.documentElement.lang = code; },
  mount(id, source) { document.getElementById(id).replaceChildren(document.getElementById(source).content); },
  text(id, value) {
    const node = document.getElementById(id);
    if (node.textContent !== value) node.textContent = value;
  },
  input(id) {
    const el = document.getElementById(id);
    return el.type === 'checkbox' ? String(+el.checked) : el.value;
  },
  value(id, value) {
    const el = document.getElementById(id);
    if (el.type === 'checkbox') el.checked = value !== '0';
    else el.value = value;
  },
  disabled(id, value) { document.getElementById(id).disabled = value; },
  inert(id, value) { document.getElementById(id).inert = value; },
  isInert(id) { return document.getElementById(id).inert; },
  hideLabel(id, hidden) { document.getElementById(id).parentElement.hidden = hidden; },
  toggle(id, name, on) { document.getElementById(id).toggleAttribute(name, on); },
  toggleClass(id, name, on) { document.getElementById(id).classList.toggle(name, on); },
  center(id) { document.getElementById(id).scrollIntoView({block:'center'}); },
  disable(selector, disabled) { document.querySelectorAll(selector).forEach(el => el.disabled = disabled); },
  toggleChild(id, selector, name, on) {
    const node = document.getElementById(id);
    node.querySelector(selector).classList.toggle(name, !!on);
  },
  childText(id, selector, label) {
    document.getElementById(id).querySelector(selector).textContent = label;
  },
  press(key, selected) {
    document.querySelectorAll('[data-'+key+']').forEach(el => el.setAttribute('aria-pressed', +el.dataset[key] === selected));
  },
  selected(key) { return +document.querySelector('[data-'+key+'][aria-pressed=true]').dataset[key]; },
  choices(key, action) { document.querySelectorAll('[data-'+key+']').forEach(el => el.onclick = () => action(+el.dataset[key])); },
  on(id, type, action) {
    document.getElementById(id)['on'+type] = e => {
      if (type === 'submit') e.preventDefault();
      action(e.target.id);
    };
  },
  table(id, rows, template, empty, emptyTemplate, mark) {
    const body = document.getElementById(id);
    const blank = !rows.length && !!empty;
    if (body.hasAttribute('data-empty') !== blank) {
      body.replaceChildren();
      body.toggleAttribute('data-empty', blank);
    }
    if (blank) rows = [[empty]];
    const source = document.getElementById(blank ? emptyTemplate : template);
    while (body.rows.length > rows.length) body.lastElementChild.remove();
    rows.forEach((cells, i) => {
      const row = body.rows[i] ?? body.appendChild(source.content.firstElementChild.cloneNode(true));
      cells.forEach((value, j) => {
        const cell = row.cells[j].firstElementChild ?? row.cells[j];
        if (cell.textContent !== value) cell.textContent = value;
        if (mark) mark(cell.dataset, j, value);
      });
    });
  }
};
