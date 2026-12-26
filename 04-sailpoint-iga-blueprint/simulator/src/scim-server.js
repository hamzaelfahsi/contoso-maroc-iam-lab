import http from 'node:http';
import crypto from 'node:crypto';
import { pathToFileURL } from 'node:url';

const SCIM_CONTENT_TYPE = 'application/scim+json';
const MAX_BODY_BYTES = 1024 * 64;

function sendJson(res, status, payload) {
  res.writeHead(status, { 'Content-Type': SCIM_CONTENT_TYPE });
  res.end(JSON.stringify(payload, null, 2));
}

function sendScimError(res, status, detail) {
  sendJson(res, status, {
    schemas: ['urn:ietf:params:scim:api:messages:2.0:Error'],
    status: String(status),
    detail,
  });
}

function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    let size = 0;
    const chunks = [];
    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > MAX_BODY_BYTES) {
        reject(new Error('PAYLOAD_TOO_LARGE'));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => {
      try {
        const raw = Buffer.concat(chunks).toString('utf8');
        resolve(raw ? JSON.parse(raw) : {});
      } catch {
        reject(new Error('INVALID_JSON'));
      }
    });
    req.on('error', reject);
  });
}

export function createScimServer() {
  const users = new Map();
  const groups = new Map([
    [
      'grp-gg-it',
      {
        schemas: ['urn:ietf:params:scim:schemas:core:2.0:Group'],
        id: 'grp-gg-it',
        displayName: 'GG-IT',
        members: [],
      },
    ],
    [
      'grp-gg-finance',
      {
        schemas: ['urn:ietf:params:scim:schemas:core:2.0:Group'],
        id: 'grp-gg-finance',
        displayName: 'GG-Finance',
        members: [],
      },
    ],
  ]);

  return http.createServer(async (req, res) => {
    const url = new URL(req.url ?? '/', 'http://127.0.0.1');
    const method = req.method ?? 'GET';
    const pathname = url.pathname;

    if (method === 'GET' && pathname === '/scim/v2/ServiceProviderConfig') {
      return sendJson(res, 200, {
        schemas: ['urn:ietf:params:scim:schemas:core:2.0:ServiceProviderConfig'],
        patch: { supported: true },
        filter: { supported: true, maxResults: 100 },
        bulk: { supported: false },
        authenticationSchemes: [
          {
            type: 'oauthbearertoken',
            name: 'OAuth Bearer Token (simulé en local)',
            description: 'En production, exiger un Bearer Token validé via Entra ID / IdP.',
          },
        ],
      });
    }

    if (method === 'GET' && pathname === '/scim/v2/Groups') {
      const list = [...groups.values()];
      return sendJson(res, 200, {
        schemas: ['urn:ietf:params:scim:api:messages:2.0:ListResponse'],
        totalResults: list.length,
        startIndex: 1,
        itemsPerPage: list.length,
        Resources: list,
      });
    }

    if (method === 'GET' && pathname === '/scim/v2/Users') {
      const filter = url.searchParams.get('filter') ?? '';
      let list = [...users.values()];
      const eqMatch = /^userName\s+eq\s+"([^"]+)"$/i.exec(filter.trim());
      if (eqMatch) {
        const expected = eqMatch[1].toLowerCase();
        list = list.filter((u) => String(u.userName ?? '').toLowerCase() === expected);
      }
      return sendJson(res, 200, {
        schemas: ['urn:ietf:params:scim:api:messages:2.0:ListResponse'],
        totalResults: list.length,
        startIndex: 1,
        itemsPerPage: list.length,
        Resources: list,
      });
    }

    if (method === 'POST' && pathname === '/scim/v2/Users') {
      let body;
      try {
        body = await readJsonBody(req);
      } catch (err) {
        return sendScimError(res, err.message === 'PAYLOAD_TOO_LARGE' ? 413 : 400, err.message);
      }

      if (!body.userName || typeof body.userName !== 'string') {
        return sendScimError(res, 400, 'Champ obligatoire userName manquant.');
      }

      const duplicate = [...users.values()].find(
        (u) => u.userName.toLowerCase() === body.userName.toLowerCase(),
      );
      if (duplicate) {
        return sendScimError(res, 409, `Un utilisateur avec userName=${body.userName} existe déjà.`);
      }

      const id = crypto.randomUUID();
      const user = {
        schemas: ['urn:ietf:params:scim:schemas:core:2.0:User'],
        id,
        externalId: body.externalId ?? null,
        userName: body.userName,
        displayName: body.displayName ?? body.userName,
        active: body.active ?? true,
        department: body.department ?? '',
        meta: {
          resourceType: 'User',
          created: new Date().toISOString(),
          lastModified: new Date().toISOString(),
          location: `/scim/v2/Users/${id}`,
        },
      };
      users.set(id, user);
      return sendJson(res, 201, user);
    }

    const userIdMatch = /^\/scim\/v2\/Users\/([a-zA-Z0-9-]+)$/.exec(pathname);
    if (userIdMatch) {
      const id = userIdMatch[1];
      const existing = users.get(id);
      if (!existing) return sendScimError(res, 404, `Utilisateur ${id} introuvable.`);

      if (method === 'GET') return sendJson(res, 200, existing);

      if (method === 'PUT') {
        let body;
        try {
          body = await readJsonBody(req);
        } catch (err) {
          return sendScimError(res, err.message === 'PAYLOAD_TOO_LARGE' ? 413 : 400, err.message);
        }
        const replaced = {
          ...existing,
          externalId: body.externalId ?? existing.externalId,
          userName: body.userName ?? existing.userName,
          displayName: body.displayName ?? existing.displayName,
          active: typeof body.active === 'boolean' ? body.active : existing.active,
          department: body.department ?? '',
          meta: { ...existing.meta, lastModified: new Date().toISOString() },
        };
        users.set(id, replaced);
        return sendJson(res, 200, replaced);
      }

      if (method === 'PATCH') {
        let body;
        try {
          body = await readJsonBody(req);
        } catch (err) {
          return sendScimError(res, err.message === 'PAYLOAD_TOO_LARGE' ? 413 : 400, err.message);
        }
        const ops = Array.isArray(body.Operations) ? body.Operations : [];
        for (const op of ops) {
          const action = String(op.op ?? '').toLowerCase();
          if (action !== 'replace' && action !== 'add') continue;
          if (op.path === 'active' && typeof op.value === 'boolean') {
            existing.active = op.value;
          } else if (op.path === 'department' && typeof op.value === 'string') {
            existing.department = op.value;
          } else if (!op.path && op.value && typeof op.value === 'object') {
            if (typeof op.value.active === 'boolean') existing.active = op.value.active;
            if (typeof op.value.department === 'string') existing.department = op.value.department;
          }
        }
        existing.meta.lastModified = new Date().toISOString();
        users.set(id, existing);
        return sendJson(res, 200, existing);
      }

      if (method === 'DELETE') {
        users.delete(id);
        res.writeHead(204);
        return res.end();
      }
    }

    return sendScimError(res, 404, `Endpoint SCIM non supporté : ${method} ${pathname}`);
  });
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const port = Number(process.env.SCIM_PORT ?? 8088);
  const server = createScimServer();
  server.listen(port, '127.0.0.1', () => {
    console.log(`Serveur SCIM 2.0 (mock local) démarré sur http://127.0.0.1:${port}/scim/v2`);
    console.log('Usage strictement local (127.0.0.1) — Ctrl+C pour arrêter.');
  });
}
