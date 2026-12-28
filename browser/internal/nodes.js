import {resource, listen} from "./host.js";

export const ui_nodes_select = (a) => document.querySelector(a) ?? false;
export const ui_nodes_Node_exists = (a) => !!a;
export const ui_nodes_Node_find = (a, b) => a.querySelector(b) ?? false;
export const ui_nodes_Node_closest = (a, b) => a.closest(b) ?? false;
export const ui_nodes_Node_matches = (a, b) => a.matches(b);
export const ui_nodes_Node_contains = (a, b) => a.contains(b);
export const ui_nodes_Node_at = (a, b, c) => a.querySelectorAll(b)[c] ?? false;
export const ui_nodes_Node_count = (a, b) => a.querySelectorAll(b).length;
export const ui_nodes_Node_clone_template = (a) => a.content.firstElementChild.cloneNode(true);
export const ui_nodes_Node_append = (a, b) => a.appendChild(b);
export const ui_nodes_Node_clear = (a) => a.replaceChildren();
export const ui_nodes_Node_remove = (a) => a.remove();
export const ui_nodes_Node_replace = (a, b) => a.replaceWith(b);
export const ui_nodes_Node_text = (a) => a.textContent;
export const ui_nodes_Node_set_text = (node, value) => {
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
export const ui_nodes_Node_attr = (a, b) => a.getAttribute(b) ?? "";
export const ui_nodes_Node_has_attr = (a, b) => a.hasAttribute(b);
export const ui_nodes_Node_set_attr = (node, key, value) => {
  if (/^(aria-label|aria-valuetext|title|content)$/i.test(key)) node.removeAttribute("data-l-" + key);
  if (node.getAttribute(key) !== value) node.setAttribute(key, value);
};
export const ui_nodes_Node_remove_attr = (node, key) => {
  if (/^(aria-label|aria-valuetext|title|content)$/i.test(key)) node.removeAttribute("data-l-" + key);
  node.removeAttribute(key);
};
export const ui_nodes_Node_toggle = (a, b, c) => a.classList.toggle(b,!!c);
export const ui_nodes_Node_value = (a) => a.value;
export const ui_nodes_Node_set_value = (a, b) => { if (a.value !== b) a.value = b; };
export const ui_nodes_Node_focus = (a) => a.focus();
export const ui_nodes_Node_active = (a) => document.activeElement === a;
export const ui_nodes_Node_dialog = (a, b) => b ? a.showModal() : a.close();
export const ui_nodes_Node_scroll_top = (a) => a.scrollTop;
export const ui_nodes_Node_scroll_to = (a, b) => { a.scrollTop = b; };
export const ui_nodes_Node_left = (a) => a.getBoundingClientRect().left;
export const ui_nodes_Node_top = (a) => a.getBoundingClientRect().top;
export const ui_nodes_Node_width = (a) => a.getBoundingClientRect().width;
export const ui_nodes_Node_height = (a) => a.getBoundingClientRect().height;
export const ui_nodes_Node_capture = (a, b) => a.setPointerCapture(b);
export const ui_nodes_on_window = (a, b) => listen(window,a,b);
export const ui_nodes_Event_target = (a) => a.target;
export const ui_nodes_Event_key = (a) => a.key ?? "";
export const ui_nodes_Event_x = (a) => a.clientX;
export const ui_nodes_Event_y = (a) => a.clientY;
export const ui_nodes_Event_pointer_id = (a) => a.pointerId;
export const ui_nodes_Event_delta_y = (a) => a.deltaY;
export const ui_nodes_Event_prevent = (a) => a.preventDefault();
export const ui_nodes_Event_stop = (a) => a.stopPropagation();
export const ui_nodes_Event_svg_x = (a, b) => new DOMPoint(a.clientX,a.clientY).matrixTransform(b.getScreenCTM().inverse()).x;
export const ui_nodes_Event_svg_y = (a, b) => new DOMPoint(a.clientX,a.clientY).matrixTransform(b.getScreenCTM().inverse()).y;
export const ui_nodes_Node_parent = node => node.parentElement ?? false;
export const ui_nodes_Node_toggle_attr = (node,name,on) => node.toggleAttribute(name,!!on);
export const ui_nodes_Node_center = node => node.scrollIntoView({block:"center"});
export const ui_nodes_Node_checked = node => node.checked;
export const ui_nodes_Node_set_checked = (node,on) => { node.checked = !!on; };
export const ui_nodes_Node_child = (self, index) => self.children[index] ?? false;
export const ui_nodes_Node_next = (self) => self.nextElementSibling ?? false;
export const ui_nodes_Node_length = (self) => self.childElementCount;
export const ui_nodes_Node_clone = (self, deep) => self.cloneNode(!!deep);
export const ui_nodes_Node_mount = (self, template) => self.replaceChildren(template.content);
export const ui_nodes_Node_activate = (self) => self.replaceWith(self.content);
export const ui_nodes_Node_progress = (self, percent) => { self.hidden=percent<0; if(percent>=0)self.value=percent/100 };
export const ui_nodes_Node_scroll_start = (self) => self.scrollIntoView({block:"start"});
export const ui_nodes_Node_reset_scroll = (self) => self.scrollTo(0,0);
export const ui_nodes_Node_href = (self) => self.href;
export const ui_nodes_Event_pointer_type = (self) => self.pointerType;
export const ui_nodes_each = (selector, callback) => document.querySelectorAll(selector).forEach(node=>callback(node));
