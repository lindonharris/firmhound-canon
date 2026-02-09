#!/bin/bash

# Verification script for self-hosted fonts

echo "================================================================"
echo "Canon Wireframes - Font Verification"
echo "================================================================"
echo ""

# Check for fonts.css
if [ -f "fonts.css" ]; then
    echo "✓ fonts.css exists"
else
    echo "✗ fonts.css missing"
    exit 1
fi

# Check HTML files reference fonts.css
html_with_fonts=$(grep -l "fonts.css" *.html | wc -l)
total_html=$(ls *.html | wc -l)

if [ "$html_with_fonts" -eq "$total_html" ]; then
    echo "✓ All $total_html HTML files reference fonts.css"
else
    echo "✗ Only $html_with_fonts of $total_html HTML files reference fonts.css"
fi

# Check no CDN references remain
cdn_refs=$(grep -l "fonts.googleapis.com\|fontshare.com" *.html 2>/dev/null | grep -v "brand-kit.html" | wc -l)
if [ "$cdn_refs" -eq 0 ]; then
    echo "✓ No CDN font references in HTML files"
else
    echo "✗ Found CDN references in $cdn_refs files"
    grep -l "fonts.googleapis.com\|fontshare.com" *.html | grep -v "brand-kit.html"
fi

# Check font files
echo ""
echo "Font Files Status:"
echo "─────────────────────────────────────────────────────────────"

expected_fonts=(
    "fonts/plus-jakarta-sans/plus-jakarta-sans-400.woff2"
    "fonts/plus-jakarta-sans/plus-jakarta-sans-500.woff2"
    "fonts/plus-jakarta-sans/plus-jakarta-sans-600.woff2"
    "fonts/plus-jakarta-sans/plus-jakarta-sans-700.woff2"
    "fonts/plus-jakarta-sans/plus-jakarta-sans-800.woff2"
    "fonts/geist-mono/geist-mono-400.woff2"
    "fonts/geist-mono/geist-mono-500.woff2"
    "fonts/satoshi/satoshi-500.woff2"
    "fonts/satoshi/satoshi-600.woff2"
    "fonts/satoshi/satoshi-700.woff2"
    "fonts/general-sans/general-sans-400.woff2"
    "fonts/general-sans/general-sans-500.woff2"
    "fonts/general-sans/general-sans-600.woff2"
)

found=0
missing=0

for font in "${expected_fonts[@]}"; do
    if [ -f "$font" ]; then
        size=$(du -h "$font" | cut -f1)
        echo "✓ $font ($size)"
        ((found++))
    else
        echo "✗ $font (missing)"
        ((missing++))
    fi
done

echo ""
echo "─────────────────────────────────────────────────────────────"
echo "Summary: $found/13 fonts present"

if [ "$missing" -gt 0 ]; then
    echo ""
    echo "⚠️  Missing $missing font files"
    echo ""
    echo "To download missing fonts, see:"
    echo "  - FONT-DOWNLOAD-GUIDE.md (detailed instructions)"
    echo "  - download-all-fonts.md (quick reference)"
    echo ""
    echo "Manual download required for:"
    if [ ! -f "fonts/satoshi/satoshi-500.woff2" ]; then
        echo "  • Satoshi: https://www.fontshare.com/fonts/satoshi"
    fi
    if [ ! -f "fonts/general-sans/general-sans-400.woff2" ]; then
        echo "  • General Sans: https://www.fontshare.com/fonts/general-sans"
    fi
    if [ ! -f "fonts/plus-jakarta-sans/plus-jakarta-sans-400.woff2" ]; then
        echo "  • Plus Jakarta Sans: https://gwfh.mranftl.com/fonts/plus-jakarta-sans"
    fi
    if [ ! -f "fonts/geist-mono/geist-mono-400.woff2" ]; then
        echo "  • Geist Mono: https://github.com/vercel/geist-font/releases/latest"
    fi
fi

# Calculate total size
if [ "$found" -gt 0 ]; then
    echo ""
    total_size=$(du -sh fonts/ 2>/dev/null | cut -f1)
    echo "Total font size: $total_size"
fi

echo ""
echo "================================================================"

if [ "$found" -eq 13 ] && [ "$html_with_fonts" -eq "$total_html" ] && [ "$cdn_refs" -eq 0 ]; then
    echo "✅ All checks passed! Fonts are production-ready."
    exit 0
else
    echo "⚠️  Some checks failed. See above for details."
    exit 1
fi
