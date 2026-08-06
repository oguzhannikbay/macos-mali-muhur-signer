// ==UserScript==
// @name         macOS e-Fatura & Mali Mühür Bypass
// @namespace    https://github.com/oguzhannikbay/macos-mali-muhur-signer
// @version      1.0
// @description  Trendyol ve e-Fatura entegratörlerindeki macOS engelini aşar.
// @author       Open Source
// @match        *://*/*
// @grant        none
// @run-at       document-start
// ==UserScript==

(function() {
    'use strict';
    const windowsUA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/127.0.0.0 Safari/537.36";
    
    try {
        Object.defineProperty(navigator, 'platform', { get: () => 'Win32' });
        Object.defineProperty(navigator, 'userAgent', { get: () => windowsUA });
        Object.defineProperty(navigator, 'appVersion', { get: () => windowsUA });
        if (navigator.userAgentData) {
            Object.defineProperty(navigator, 'userAgentData', {
                get: () => ({
                    brands: [{brand: 'Google Chrome', version: '127'}, {brand: 'Chromium', version: '127'}],
                    mobile: false,
                    platform: 'Windows',
                    getHighEntropyValues: () => Promise.resolve({platform: 'Windows', platformVersion: '10.0.0'})
                })
            });
        }
    } catch (e) {}
})();
