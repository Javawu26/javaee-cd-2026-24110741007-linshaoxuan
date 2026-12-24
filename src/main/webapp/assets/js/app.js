/* GradeFlow · progressive UI interactions. No dependencies. */
(function () {
    "use strict";

    var body = document.body;

    /* Mobile navigation ---------------------------------------------------- */
    var sidebarToggles = document.querySelectorAll("[data-sidebar-toggle]");
    var sidebarClosers = document.querySelectorAll("[data-sidebar-close]");
    var sidebarLinks = document.querySelectorAll(".sidebar .nav-item");

    function openSidebar() {
        body.classList.add("sidebar-open");
        var toggle = document.querySelector("[data-sidebar-toggle]");
        if (toggle) {
            toggle.setAttribute("aria-expanded", "true");
        }
    }

    function closeSidebar() {
        body.classList.remove("sidebar-open");
        var toggle = document.querySelector("[data-sidebar-toggle]");
        if (toggle) {
            toggle.setAttribute("aria-expanded", "false");
        }
    }

    sidebarToggles.forEach(function (toggle) {
        toggle.addEventListener("click", function () {
            if (body.classList.contains("sidebar-open")) {
                closeSidebar();
            } else {
                openSidebar();
            }
        });
    });

    sidebarClosers.forEach(function (closer) {
        closer.addEventListener("click", closeSidebar);
    });

    sidebarLinks.forEach(function (link) {
        link.addEventListener("click", function () {
            if (window.matchMedia("(max-width: 1024px)").matches) {
                closeSidebar();
            }
        });
    });

    document.addEventListener("keydown", function (event) {
        if (event.key === "Escape") {
            closeSidebar();
        }
    });

    /* Flash messages ------------------------------------------------------- */
    document.querySelectorAll("[data-flash]").forEach(function (flash) {
        var close = flash.querySelector("[data-flash-close]");
        var hide = function () {
            if (!flash.isConnected || flash.classList.contains("is-leaving")) {
                return;
            }
            flash.classList.add("is-leaving");
            window.setTimeout(function () {
                flash.remove();
            }, 260);
        };
        if (close) {
            close.addEventListener("click", hide);
        }
        window.setTimeout(hide, 8000);
    });

    /* Destructive actions -------------------------------------------------- */
    document.querySelectorAll("form[data-confirm]").forEach(function (form) {
        form.addEventListener("submit", function (event) {
            var message = form.getAttribute("data-confirm") || "确定执行此操作吗？";
            if (!window.confirm(message)) {
                event.preventDefault();
            }
        });
    });

    /* Password visibility -------------------------------------------------- */
    document.querySelectorAll("[data-password-toggle]").forEach(function (button) {
        button.addEventListener("click", function () {
            var shell = button.closest(".input-shell");
            var input = shell ? shell.querySelector("input") : null;
            if (!input) {
                return;
            }
            var show = input.type === "password";
            input.type = show ? "text" : "password";
            button.setAttribute("aria-label", show ? "隐藏密码" : "显示密码");
            button.classList.toggle("is-showing", show);
            input.focus({ preventScroll: true });
        });
    });

    /* Quick-fill demo accounts -------------------------------------------- */
    document.querySelectorAll("[data-demo-username]").forEach(function (button) {
        button.addEventListener("click", function () {
            var usernameInput = document.getElementById("login-username");
            var passwordInput = document.getElementById("login-password");
            if (!usernameInput || !passwordInput) {
                return;
            }
            usernameInput.value = button.getAttribute("data-demo-username") || "";
            passwordInput.value = button.getAttribute("data-demo-password") || "";
            passwordInput.focus();
            passwordInput.select();
        });
    });

    /* Score sheet live row totals ----------------------------------------- */
    var scoreForm = document.querySelector("[data-score-form]");
    if (scoreForm) {
        var rows = scoreForm.querySelectorAll("[data-student-row]");

        function formatNumber(value) {
            return value.toFixed(1);
        }

        function refreshRow(row) {
            var inputs = row.querySelectorAll("[data-score-input]");
            var total = 0;
            var count = 0;
            var passed = 0;
            var hasInvalid = false;

            inputs.forEach(function (input) {
                var raw = input.value.trim();
                if (raw === "") {
                    input.classList.remove("is-invalid");
                    input.removeAttribute("title");
                    input.removeAttribute("aria-invalid");
                    return;
                }
                var value = Number(raw);
                var valid = Number.isFinite(value) && value >= 0 && value <= 100;
                if (!valid) {
                    hasInvalid = true;
                    input.classList.add("is-invalid");
                    input.setAttribute("aria-invalid", "true");
                    input.title = "分数需在 0–100 之间";
                    return;
                }
                input.classList.remove("is-invalid");
                input.removeAttribute("title");
                input.removeAttribute("aria-invalid");
                total += value;
                count += 1;
                if (value >= 60) {
                    passed += 1;
                }
            });

            var totalCell = row.querySelector("[data-row-total]");
            var avgCell = row.querySelector("[data-row-avg]");
            var passCell = row.querySelector("[data-row-pass]");
            if (totalCell) {
                totalCell.textContent = count === 0 ? "—" : formatNumber(total);
            }
            if (avgCell) {
                avgCell.textContent = count === 0 ? "—" : formatNumber(total / count);
            }
            if (passCell) {
                passCell.textContent = count === 0 ? "—" : passed + "/" + count;
            }
            if (hasInvalid) {
                row.classList.add("has-invalid-score");
            } else {
                row.classList.remove("has-invalid-score");
            }
        }

        rows.forEach(function (row) {
            var inputs = row.querySelectorAll("[data-score-input]");
            inputs.forEach(function (input) {
                input.addEventListener("input", function () {
                    refreshRow(row);
                });
                input.addEventListener("change", function () {
                    refreshRow(row);
                });
            });
            refreshRow(row);
        });

        scoreForm.addEventListener("reset", function () {
            window.setTimeout(function () {
                rows.forEach(refreshRow);
            }, 0);
        });
    }
})();
