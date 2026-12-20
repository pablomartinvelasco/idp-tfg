import { createApp } from '@backstage/frontend-defaults';
import catalogPlugin from '@backstage/plugin-catalog/alpha';
import { navModule } from './modules/nav';
import { homeModule } from './modules/home';
import { authModule } from './modules/auth';
import { themeModule } from './modules/theme';
import { observabilityModule } from './modules/observability';
import { scmAuthModule } from './modules/scm-auth';

export default createApp({
  features: [
    catalogPlugin,
    navModule,
    homeModule,
    authModule,
    themeModule,
    observabilityModule,
    scmAuthModule,
  ],
});
