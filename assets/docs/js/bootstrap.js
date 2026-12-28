// Import the Bootstrap components we want to use.
// See https://github.com/twbs/bootstrap/blob/main/js/index.umd.js
import Tab from "/js/bootstrap/src/tab";
import Collapse from "/js/bootstrap/src/collapse";
import Dropdown from "/js/bootstrap/src/dropdown";
import ScrollSpy from "js/bootstrap/src/scrollspy";
import Tooltip from "js/bootstrap/src/tooltip";
import SelectorEngine from "js/bootstrap/src/dom/selector-engine";

// ScrollSpy uses a heading's link as a CSS selector, and "#1-install" is not a
// valid one: a heading that starts with a digit stopped the script. Look such a
// heading up by its escaped ID.
const findOne = SelectorEngine.findOne;
SelectorEngine.findOne = (selector, element) => {
    try {
        return findOne(selector, element);
    } catch (error) {
        if (!selector.startsWith("#")) throw error;
        return findOne(`#${CSS.escape(selector.slice(1))}`, element);
    }
};

export default {
    Tab,
    Collapse,
    Dropdown,
    ScrollSpy,
    Tooltip
}

window.Collapse = Collapse;
window.Tooltip = Tooltip;