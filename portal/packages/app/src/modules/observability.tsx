import { Link, List, ListItem } from '@material-ui/core';
import { createFrontendModule } from '@backstage/frontend-plugin-api';
import { useEntity } from '@backstage/plugin-catalog-react';
import { EntityContentBlueprint } from '@backstage/plugin-catalog-react/alpha';

const kubernetesId = 'backstage.io/kubernetes-id';

function ServiceMetrics() {
  const { entity } = useEntity();
  const service = entity.metadata.annotations?.[kubernetesId];
  if (!service) return null;

  return (
    <List>
      {['dev', 'staging'].map(environment => {
        const dashboard = new URL(
          'http://grafana.localtest.me/d/idp-servicios/servicios-idp',
        );
        dashboard.searchParams.set('var-namespace', `apps-${environment}`);
        dashboard.searchParams.set('var-service', service);
        return (
          <ListItem key={environment}>
            <Link href={dashboard.href} target="_blank" rel="noopener noreferrer">
              Abrir métricas de {environment} en Grafana
            </Link>
          </ListItem>
        );
      })}
    </List>
  );
}

export const observabilityModule = createFrontendModule({
  pluginId: 'catalog',
  extensions: [
    EntityContentBlueprint.make({
      name: 'metrics',
      params: {
        path: '/metrics',
        title: 'Métricas',
        filter: entity =>
          entity.kind === 'Component' &&
          Boolean(entity.metadata.annotations?.[kubernetesId]),
        loader: async () => <ServiceMetrics />,
      },
    }),
  ],
});
