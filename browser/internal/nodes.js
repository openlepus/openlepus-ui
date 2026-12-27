
// @field select
adapters["ui.nodes"].select = (a) => document.querySelector(a) ?? false;
// @field Node_exists
adapters["ui.nodes"].Node_exists = (a) => !!a;
// @field Node_find
adapters["ui.nodes"].Node_find = (a, b) => a.querySelector(b) ?? false;
// @field Node_closest
adapters["ui.nodes"].Node_closest = (a, b) => a.closest(b) ?? false;
// @field Node_matches
adapters["ui.nodes"].Node_matches = (a, b) => a.matches(b);
// @field Node_contains
adapters["ui.nodes"].Node_contains = (a, b) => a.contains(b);
// @field Node_at
adapters["ui.nodes"].Node_at = (a, b, c) => a.querySelectorAll(b)[c] ?? false;
// @field Node_count
adapters["ui.nodes"].Node_count = (a, b) => a.querySelectorAll(b).length;
// @field Node_clone_template
adapters["ui.nodes"].Node_clone_template = (a) => a.content.firstElementChild.cloneNode(true);
// @field Node_append
adapters["ui.nodes"].Node_append = (a, b) => a.appendChild(b);
// @field Node_clear
adapters["ui.nodes"].Node_clear = (a) => a.replaceChildren();
// @field Node_remove
adapters["ui.nodes"].Node_remove = (a) => a.remove();
// @field Node_replace
adapters["ui.nodes"].Node_replace = (a, b) => a.replaceWith(b);
// @field Node_text
adapters["ui.nodes"].Node_text = (a) => a.textContent;
// @field Node_set_text
adapters["ui.nodes"].Node_set_text = (node, value) => {
  // The first live reading may equal the server-rendered placeholder.
  if (node.hasAttribute) {
    if (node.childNodes.length > 1) {
      for (const name of node.getAttributeNames()) {
        if (/^data-l-[0-9]+$/.test(name)) node.removeAttribute(name);
      }
    } else if (node.hasAttribute("data-l-0")) {
      node.removeAttribute("data-l-0");
    }
  }
  if (node.textContent !== value) node.textContent = value;
};
// @field Node_attr
adapters["ui.nodes"].Node_attr = (a, b) => a.getAttribute(b) ?? "";
// @field Node_has_attr
adapters["ui.nodes"].Node_has_attr = (a, b) => a.hasAttribute(b);
// @field Node_set_attr
adapters["ui.nodes"].Node_set_attr = (node, key, value) => {
  if (/^(aria-label|aria-valuetext|title|content)$/i.test(key)) node.removeAttribute("data-l-" + key);
  if (node.getAttribute(key) !== value) node.setAttribute(key, value);
};
// @field Node_remove_attr
adapters["ui.nodes"].Node_remove_attr = (node, key) => {
  if (/^(aria-label|aria-valuetext|title|content)$/i.test(key)) node.removeAttribute("data-l-" + key);
  node.removeAttribute(key);
};
// @field Node_toggle
adapters["ui.nodes"].Node_toggle = (a, b, c) => a.classList.toggle(b,!!c);
// @field Node_value
adapters["ui.nodes"].Node_value = (a) => a.value;
// @field Node_set_value
adapters["ui.nodes"].Node_set_value = (a, b) => { if (a.value !== b) a.value = b; };
// @field Node_focus
adapters["ui.nodes"].Node_focus = (a) => a.focus();
// @field Node_active
adapters["ui.nodes"].Node_active = (a) => document.activeElement === a;
// @field Node_dialog
adapters["ui.nodes"].Node_dialog = (a, b) => b ? a.showModal() : a.close();
// @field Node_scroll_top
adapters["ui.nodes"].Node_scroll_top = (a) => a.scrollTop;
// @field Node_scroll_to
adapters["ui.nodes"].Node_scroll_to = (a, b) => { a.scrollTop = b; };
// @field Node_left
adapters["ui.nodes"].Node_left = (a) => a.getBoundingClientRect().left;
// @field Node_top
adapters["ui.nodes"].Node_top = (a) => a.getBoundingClientRect().top;
// @field Node_width
adapters["ui.nodes"].Node_width = (a) => a.getBoundingClientRect().width;
// @field Node_height
adapters["ui.nodes"].Node_height = (a) => a.getBoundingClientRect().height;
// @field Node_capture
adapters["ui.nodes"].Node_capture = (a, b) => a.setPointerCapture(b);
// @field on_window
adapters["ui.nodes"].on_window = (a, b) => listen(window,a,b);
// @field Event_target
adapters["ui.nodes"].Event_target = (a) => a.target;
// @field Event_key
adapters["ui.nodes"].Event_key = (a) => a.key ?? "";
// @field Event_x
adapters["ui.nodes"].Event_x = (a) => a.clientX;
// @field Event_y
adapters["ui.nodes"].Event_y = (a) => a.clientY;
// @field Event_pointer_id
adapters["ui.nodes"].Event_pointer_id = (a) => a.pointerId;
// @field Event_delta_y
adapters["ui.nodes"].Event_delta_y = (a) => a.deltaY;
// @field Event_prevent
adapters["ui.nodes"].Event_prevent = (a) => a.preventDefault();
// @field Event_stop
adapters["ui.nodes"].Event_stop = (a) => a.stopPropagation();
// @field Event_svg_x
adapters["ui.nodes"].Event_svg_x = (a, b) => new DOMPoint(a.clientX,a.clientY).matrixTransform(b.getScreenCTM().inverse()).x;
// @field Event_svg_y
adapters["ui.nodes"].Event_svg_y = (a, b) => new DOMPoint(a.clientX,a.clientY).matrixTransform(b.getScreenCTM().inverse()).y;
// @field Node_parent
adapters["ui.nodes"].Node_parent = node => node.parentElement ?? false;
// @field Node_toggle_attr
adapters["ui.nodes"].Node_toggle_attr = (node,name,on) => node.toggleAttribute(name,!!on);
// @field Node_center
adapters["ui.nodes"].Node_center = node => node.scrollIntoView({block:"center"});
// @field Node_checked
adapters["ui.nodes"].Node_checked = node => node.checked;
// @field Node_set_checked
adapters["ui.nodes"].Node_set_checked = (node,on) => { node.checked = !!on; };
// @field Node_child
adapters["ui.nodes"].Node_child = (self, index) => self.children[index] ?? false;
// @field Node_next
adapters["ui.nodes"].Node_next = (self) => self.nextElementSibling ?? false;
// @field Node_length
adapters["ui.nodes"].Node_length = (self) => self.childElementCount;
// @field Node_clone
adapters["ui.nodes"].Node_clone = (self, deep) => self.cloneNode(!!deep);
// @field Node_mount
adapters["ui.nodes"].Node_mount = (self, template) => self.replaceChildren(template.content);
// @field Node_activate
adapters["ui.nodes"].Node_activate = (self) => self.replaceWith(self.content);
// @field Node_progress
adapters["ui.nodes"].Node_progress = (self, percent) => { self.hidden=percent<0; if(percent>=0)self.value=percent/100 };
// @field Node_scroll_start
adapters["ui.nodes"].Node_scroll_start = (self) => self.scrollIntoView({block:"start"});
// @field Node_reset_scroll
adapters["ui.nodes"].Node_reset_scroll = (self) => self.scrollTo(0,0);
// @field Node_href
adapters["ui.nodes"].Node_href = (self) => self.href;
// @field Event_pointer_type
adapters["ui.nodes"].Event_pointer_type = (self) => self.pointerType;
// @field each
adapters["ui.nodes"].each = (selector, callback) => document.querySelectorAll(selector).forEach(node=>callback(node));
