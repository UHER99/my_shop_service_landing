'use strict';

const { createStrapi } = require('@strapi/strapi');
const { resolve } = require('node:path');

createStrapi({ distDir: resolve(__dirname, 'dist') }).start();
