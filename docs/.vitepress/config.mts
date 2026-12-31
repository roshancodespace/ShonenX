import { withMermaid } from 'vitepress-plugin-mermaid'

export default withMermaid({
  title: "ShonenX",
  description: "Official user & developer documentation for ShonenX.",
  base: '/ShonenX/',
  cleanUrls: true,
  mermaid: {
    fontFamily: 'Montserrat, "Inter", sans-serif',
    themeVariables: {
      fontFamily: 'Montserrat, "Inter", sans-serif',
      fontSize: '14px'
    }
  },
  head: [
    ['link', { rel: 'preconnect', href: 'https://fonts.googleapis.com' }],
    ['link', { rel: 'preconnect', href: 'https://fonts.gstatic.com', crossorigin: '' }],
    ['link', { href: 'https://fonts.googleapis.com/css2?family=Montserrat:ital,wght@0,100..900;1,100..900&display=swap', rel: 'stylesheet' }]
  ],
  themeConfig: {
    logo: '/app_icon.png',
    lastUpdated: {
      text: 'Last updated',
      formatOptions: {
        dateStyle: 'medium'
      }
    },
    editLink: {
      pattern: 'https://github.com/roshancodespace/ShonenX/edit/main/docs/:path',
      text: 'Edit this page'
    },
    footer: {
      message: 'Released under the <a href="https://github.com/roshancodespace/ShonenX/blob/main/LICENSE" target="_blank" rel="noopener">GNU General Public License v3.0</a> • <a href="/ShonenX/privacy-policy">Privacy Policy</a>',
      copyright: 'Copyright © 2026-present Roshan (<a href="https://github.com/roshancodespace" target="_blank" rel="noopener">@roshancodespace</a>)'
    },
    nav: [
      { text: 'Home', link: '/' },
      { text: 'User Guide', link: '/guide/installation' },
      { text: 'Developers', link: '/dev/setup' },
      { text: 'Privacy Policy', link: '/privacy-policy' },
      { text: 'Donate', link: 'https://www.buymeacoffee.com/roshan.codespace' }
    ],

    sidebar: [
      {
        text: 'User Guide',
        items: [
          { text: 'Installation', link: '/guide/installation' },
          { text: 'Extensions & Addons', link: '/guide/extensions' },
          { text: 'Features', link: '/guide/features' }
        ]
      },
      {
        text: 'Developers',
        items: [
          { text: 'Local Setup', link: '/dev/setup' },
          { text: 'Architecture', link: '/dev/architecture' },
          { text: 'Core Systems', link: '/dev/systems' },
          { text: 'Localization', link: '/dev/localization' },
          { text: 'Contributing', link: '/dev/contributing' }
        ]
      },
      {
        text: 'Legal',
        items: [
          { text: 'Privacy Policy', link: '/privacy-policy' }
        ]
      }
    ],

    socialLinks: [
      { icon: 'github', link: 'https://github.com/roshancodespace/ShonenX' },
      { icon: 'discord', link: 'https://discord.gg/uJyXZYSmH4' }
    ],

    search: {
      provider: 'local'
    }
  }
})
