import {
  ApiBlueprint,
  createFrontendModule,
  githubAuthApiRef,
} from '@backstage/frontend-plugin-api';
import { ScmAuth, scmAuthApiRef } from '@backstage/integration-react';

// Ámbitos mínimos de GitHub para el autoservicio (ADR-0010, mínimo privilegio).
// ScmAuth.forGithub fija por defecto `repo read:org read:user` (+ `gist` para escritura), que
// daría a la sesión acceso a repositorios privados, organizaciones y gists. Aquí solo se pide
// `read:user`; los permisos de escritura (`public_repo`, `workflow`) los añade la plantilla
// (`requestUserCredentials.additionalScopes` en templates/go-service/template.yaml).
const githubScmAuth = ApiBlueprint.make({
  name: 'scm-auth',
  params: defineParams =>
    defineParams({
      api: scmAuthApiRef,
      deps: { githubAuthApi: githubAuthApiRef },
      factory: ({ githubAuthApi }) =>
        ScmAuth.forAuthApi(githubAuthApi, {
          host: 'github.com',
          scopeMapping: { default: ['read:user'], repoWrite: [] },
        }),
    }),
});

export const scmAuthModule = createFrontendModule({
  pluginId: 'app',
  extensions: [githubScmAuth],
});
