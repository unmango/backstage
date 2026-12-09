import { createBackendModule } from '@backstage/backend-plugin-api';
import {
  keycloakTransformerExtensionPoint,
  sanitizeGroupNameTransformer,
  sanitizeUserNameTransformer,
} from '@backstage-community/plugin-catalog-backend-module-keycloak';

const usersGroup = 'backstage-users';
const isShown = (name: string) => name.startsWith('backstage-');

export default createBackendModule({
  pluginId: 'catalog',
  moduleId: 'keycloak-transformer',
  register(reg) {
    reg.registerInit({
      deps: { keycloak: keycloakTransformerExtensionPoint },
      async init({ keycloak }) {
        keycloak.setUserTransformer(async (entity, user, realm, groups) => {
          const members = groups.find(g => g.name === usersGroup)?.members;
          if (!user.username || !members?.includes(user.username)) {
            return undefined;
          }
          const sanitized = await sanitizeUserNameTransformer(
            entity,
            user,
            realm,
            groups,
          );
          if (sanitized?.spec.memberOf) {
            sanitized.spec.memberOf = sanitized.spec.memberOf.filter(isShown);
          }
          return sanitized;
        });
        keycloak.setGroupTransformer(async (entity, group, realm) =>
          group.name && isShown(group.name)
            ? sanitizeGroupNameTransformer(entity, group, realm)
            : undefined,
        );
      },
    });
  },
});
