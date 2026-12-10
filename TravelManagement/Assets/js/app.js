$(document).ready(function () {
    // Mobile sidebar toggle
    $('#btnSidebarToggle').on('click', function () {
        $('#tmSidebar').toggleClass('open');
    });

    // Highlight active sidebar navigation link
    var currentPath = window.location.pathname.toLowerCase();
    $('.tm-nav-link').each(function () {
        var href = $(this).attr('href');
        if (!href) return;
        var cleanHref = href.replace('~', '').toLowerCase();
        if (currentPath.indexOf(cleanHref) !== -1 && cleanHref.length > 1) {
            $(this).addClass('active');
        }
    });
});

// Shared live booking total calculator
function calcBookingTotals(baseId, taxId, svcId, discId, totalLabelId, paidId, balLabelId) {
    var base = parseFloat($('#' + baseId).val()) || 0;
    var tax = parseFloat($('#' + taxId).val()) || 0;
    var svc = parseFloat($('#' + svcId).val()) || 0;
    var disc = parseFloat($('#' + discId).val()) || 0;
    var paid = parseFloat($('#' + paidId).val()) || 0;
    var total = Math.max(0, (base + tax + svc) - disc);
    var balance = Math.max(0, total - paid);
    $('#' + totalLabelId).text(total.toFixed(2));
    $('#' + balLabelId).text(balance.toFixed(2));
}
