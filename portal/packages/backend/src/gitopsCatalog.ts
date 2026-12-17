import { coreServices, createBackendModule } from '@backstage/backend-plugin-api';
import {
  catalogProcessingExtensionPoint,
  processingResult,
} from '@backstage/plugin-catalog-node';

export const gitopsCatalogModule = createBackendModule({
  pluginId: 'catalog',
  moduleId: 'gitops-services',
  register(reg) {
    reg.registerInit({
      deps: {
        catalog: catalogProcessingExtensionPoint,
        reader: coreServices.urlReader,
      },
      async init({ catalog, reader }) {
        catalog.addProcessor({
          getProcessorName: () => 'GitOpsServicesProcessor',
          async readLocation(location, _optional, emit) {
            if (location.type !== 'idp-gitops-services') return false;

            const tree = await reader.readTree(location.target);
            const base = location.target
              .replace('/tree/', '/blob/')
              .replace(/\/$/, '');
            for (const { path } of await tree.files()) {
              if (!/^svc-[a-z0-9-]+\/catalog-info\.yaml$/.test(path)) continue;
              emit(
                processingResult.location({
                  type: 'url',
                  target: `${base}/${path}`,
                }),
              );
            }
            return true;
          },
        });
      },
    });
  },
});
