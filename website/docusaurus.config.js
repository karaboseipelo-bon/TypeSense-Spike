// @ts-check

import {themes as prismThemes} from 'prism-react-renderer';

/** @type {import('@docusaurus/types').Config} */
const config = {
  title: 'Typesense Cluster Docs',
  tagline: 'Complete Typesense cluster setup with Docker Compose and Docker Swarm',
  favicon: 'img/favicon.svg',

  url: 'https://your-docs-site.example.com',
  baseUrl: '/',

  organizationName: 'typesense-cluster',
  projectName: 'typesense-cluster',

  onBrokenLinks: 'warn',

  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },

  presets: [
    [
      'classic',
      /** @type {import('@docusaurus/preset-classic').Options} */
      ({
        docs: {
          sidebarPath: './sidebars.js',
        },
        blog: false,
        theme: {
          customCss: './src/css/custom.css',
        },
      }),
    ],
  ],

  themeConfig:
    /** @type {import('@docusaurus/preset-classic').ThemeConfig} */
    ({
      navbar: {
        title: 'Typesense Cluster',
        items: [
          {
            type: 'docSidebar',
            sidebarId: 'docsSidebar',
            position: 'left',
            label: 'Documentation',
          },
          {
            href: 'https://typesense.org/docs/',
            label: 'Typesense Docs',
            position: 'right',
          },
          {
            href: 'https://github.com/typesense/typesense',
            label: 'GitHub',
            position: 'right',
          },
        ],
      },
      footer: {
        style: 'dark',
        links: [
          {
            title: 'Documentation',
            items: [
              {
                label: 'Quick Start',
                to: '/docs/quickstart',
              },
              {
                label: 'Architecture',
                to: '/docs/architecture',
              },
            ],
          },
          {
            title: 'Resources',
            items: [
              {
                label: 'Typesense Documentation',
                href: 'https://typesense.org/docs/',
              },
              {
                label: 'Docker Swarm Guide',
                href: 'https://typesense.org/docs/guide/docker-swarm-high-availability.html',
              },
            ],
          },
        ],
        copyright: `Copyright © ${new Date().getFullYear()} Typesense Cluster. Built with Docusaurus.`,
      },
      prism: {
        theme: prismThemes.github,
        darkTheme: prismThemes.dracula,
        additionalLanguages: ['bash', 'yaml', 'json'],
      },
    }),
};

export default config;
