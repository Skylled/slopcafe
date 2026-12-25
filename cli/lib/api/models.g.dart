// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AddNoteResponse _$AddNoteResponseFromJson(Map<String, dynamic> json) =>
    _AddNoteResponse(
      publicId: json['public_id'] as String,
      openNotesForAgent: (json['open_notes_for_agent'] as num).toInt(),
      openNotesForOperator: (json['open_notes_for_operator'] as num).toInt(),
      note: DocumentNote.fromJson(json['note'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AddNoteResponseToJson(_AddNoteResponse instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'open_notes_for_agent': instance.openNotesForAgent,
      'open_notes_for_operator': instance.openNotesForOperator,
      'note': instance.note,
    };

_DocumentNote _$DocumentNoteFromJson(Map<String, dynamic> json) =>
    _DocumentNote(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      via: json['via'] as String,
      authorKind: json['author_kind'] as String,
      version: (json['version'] as num).toInt(),
      body: json['body'] as String,
      authorId: json['author_id'] as String?,
      authorName: json['author_name'] as String?,
      authorClientId: json['author_client_id'] as String?,
      data: json['data'],
      resolves: json['resolves'] as String?,
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
      resolvedBy: json['resolved_by'] as String?,
    );

Map<String, dynamic> _$DocumentNoteToJson(_DocumentNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'created_at': instance.createdAt.toIso8601String(),
      'via': instance.via,
      'author_kind': instance.authorKind,
      'version': instance.version,
      'body': instance.body,
      'author_id': instance.authorId,
      'author_name': instance.authorName,
      'author_client_id': instance.authorClientId,
      'data': instance.data,
      'resolves': instance.resolves,
      'resolved_at': instance.resolvedAt?.toIso8601String(),
      'resolved_by': instance.resolvedBy,
    };

_AppleAppSiteAssociationResponse _$AppleAppSiteAssociationResponseFromJson(
  Map<String, dynamic> json,
) => _AppleAppSiteAssociationResponse(
  applinks: AppleAppSiteAssociationResponseApplinks.fromJson(
    json['applinks'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$AppleAppSiteAssociationResponseToJson(
  _AppleAppSiteAssociationResponse instance,
) => <String, dynamic>{'applinks': instance.applinks};

_AppleAppSiteAssociationResponseApplinks
_$AppleAppSiteAssociationResponseApplinksFromJson(Map<String, dynamic> json) =>
    _AppleAppSiteAssociationResponseApplinks(
      apps: (json['apps'] as List<dynamic>).map((e) => e as String).toList(),
      components: (json['components'] as List<dynamic>)
          .map(
            (e) => AppleAppSiteAssociationResponseApplinksComponents.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$AppleAppSiteAssociationResponseApplinksToJson(
  _AppleAppSiteAssociationResponseApplinks instance,
) => <String, dynamic>{
  'apps': instance.apps,
  'components': instance.components,
};

_AppleAppSiteAssociationResponseApplinksComponents
_$AppleAppSiteAssociationResponseApplinksComponentsFromJson(
  Map<String, dynamic> json,
) => _AppleAppSiteAssociationResponseApplinksComponents(
  appID: json['appID'] as String,
  paths: (json['paths'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$AppleAppSiteAssociationResponseApplinksComponentsToJson(
  _AppleAppSiteAssociationResponseApplinksComponents instance,
) => <String, dynamic>{'appID': instance.appID, 'paths': instance.paths};

_AuditEvent _$AuditEventFromJson(Map<String, dynamic> json) => _AuditEvent(
  id: json['id'] as String,
  at: json['at'] as String,
  kind: json['kind'] as String,
  principalKind: json['principal_kind'] as String,
  outcome: json['outcome'] as String,
  agentId: json['agent_id'] as String?,
  clientId: json['client_id'] as String?,
  keyId: json['key_id'] as String?,
  documentId: json['document_id'] as String?,
  detail: json['detail'],
  requestId: json['request_id'] as String?,
);

Map<String, dynamic> _$AuditEventToJson(_AuditEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'at': instance.at,
      'kind': instance.kind,
      'principal_kind': instance.principalKind,
      'outcome': instance.outcome,
      'agent_id': instance.agentId,
      'client_id': instance.clientId,
      'key_id': instance.keyId,
      'document_id': instance.documentId,
      'detail': instance.detail,
      'request_id': instance.requestId,
    };

_BackfillResponse _$BackfillResponseFromJson(Map<String, dynamic> json) =>
    _BackfillResponse(
      mode: json['mode'] as String,
      scanned: (json['scanned'] as num).toInt(),
      embedded: (json['embedded'] as num).toInt(),
      vectors: (json['vectors'] as num).toInt(),
      skipped: (json['skipped'] as num).toInt(),
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$BackfillResponseToJson(_BackfillResponse instance) =>
    <String, dynamic>{
      'mode': instance.mode,
      'scanned': instance.scanned,
      'embedded': instance.embedded,
      'vectors': instance.vectors,
      'skipped': instance.skipped,
      'next_cursor': instance.nextCursor,
    };

_ClearSlugRedirectResponse _$ClearSlugRedirectResponseFromJson(
  Map<String, dynamic> json,
) => _ClearSlugRedirectResponse(
  slug: json['slug'] as String,
  redirectTo: json['redirect_to'],
);

Map<String, dynamic> _$ClearSlugRedirectResponseToJson(
  _ClearSlugRedirectResponse instance,
) => <String, dynamic>{
  'slug': instance.slug,
  'redirect_to': instance.redirectTo,
};

_CreateOAuthClientResponse _$CreateOAuthClientResponseFromJson(
  Map<String, dynamic> json,
) => _CreateOAuthClientResponse(
  clientId: json['client_id'] as String,
  clientSecret: json['client_secret'] as String,
  mcpUrl: json['mcp_url'] as String,
  agentId: json['agent_id'] as String,
  agentName: json['agent_name'] as String,
  redirectUris: (json['redirect_uris'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  note: json['note'] as String,
);

Map<String, dynamic> _$CreateOAuthClientResponseToJson(
  _CreateOAuthClientResponse instance,
) => <String, dynamic>{
  'client_id': instance.clientId,
  'client_secret': instance.clientSecret,
  'mcp_url': instance.mcpUrl,
  'agent_id': instance.agentId,
  'agent_name': instance.agentName,
  'redirect_uris': instance.redirectUris,
  'note': instance.note,
};

_CreateUnboundOAuthClientResponse _$CreateUnboundOAuthClientResponseFromJson(
  Map<String, dynamic> json,
) => _CreateUnboundOAuthClientResponse(
  clientId: json['client_id'] as String,
  clientSecret: json['client_secret'] as String,
  mcpUrl: json['mcp_url'] as String,
  redirectUris: (json['redirect_uris'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  note: json['note'] as String,
);

Map<String, dynamic> _$CreateUnboundOAuthClientResponseToJson(
  _CreateUnboundOAuthClientResponse instance,
) => <String, dynamic>{
  'client_id': instance.clientId,
  'client_secret': instance.clientSecret,
  'mcp_url': instance.mcpUrl,
  'redirect_uris': instance.redirectUris,
  'note': instance.note,
};

_DeleteNoteResponse _$DeleteNoteResponseFromJson(Map<String, dynamic> json) =>
    _DeleteNoteResponse(
      publicId: json['public_id'] as String,
      openNotesForAgent: (json['open_notes_for_agent'] as num).toInt(),
      openNotesForOperator: (json['open_notes_for_operator'] as num).toInt(),
      noteId: json['note_id'] as String,
      deleted: json['deleted'] as bool,
    );

Map<String, dynamic> _$DeleteNoteResponseToJson(_DeleteNoteResponse instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'open_notes_for_agent': instance.openNotesForAgent,
      'open_notes_for_operator': instance.openNotesForOperator,
      'note_id': instance.noteId,
      'deleted': instance.deleted,
    };

_DiffSide _$DiffSideFromJson(Map<String, dynamic> json) => _DiffSide(
  version: (json['version'] as num).toInt(),
  sourceFormat: json['source_format'] as String,
  scriptProfile: json['script_profile'] as String,
  sanitizerV: json['sanitizer_v'] as String,
  title: json['title'] as String?,
  description: json['description'] as String?,
);

Map<String, dynamic> _$DiffSideToJson(_DiffSide instance) => <String, dynamic>{
  'version': instance.version,
  'source_format': instance.sourceFormat,
  'script_profile': instance.scriptProfile,
  'sanitizer_v': instance.sanitizerV,
  'title': instance.title,
  'description': instance.description,
};

_DocumentDiffResponse _$DocumentDiffResponseFromJson(
  Map<String, dynamic> json,
) => _DocumentDiffResponse(
  publicId: json['public_id'] as String,
  representation: json['representation'] as String,
  format: json['format'] as String,
  from: DiffSide.fromJson(json['from'] as Map<String, dynamic>),
  to: DiffSide.fromJson(json['to'] as Map<String, dynamic>),
  currentVersion: (json['current_version'] as num).toInt(),
  tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
  status: json['status'] as String,
  identicalValue: json['identical'] as bool,
  markupOnly: json['markup_only'] as bool,
  unshownMarkup: json['unshown_markup'] as bool,
  unified: json['unified'] as String,
  truncated: json['truncated'] as bool,
  truncatedBy: (json['truncated_by'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  publishedVersion: (json['published_version'] as num?)?.toInt(),
  converterV: json['converter_v'] as String?,
  slug: json['slug'] as String?,
  supersededBy: json['superseded_by'] as String?,
  added: (json['added'] as num?)?.toInt(),
  removed: (json['removed'] as num?)?.toInt(),
  unsanitized: json['unsanitized'] as bool?,
);

Map<String, dynamic> _$DocumentDiffResponseToJson(
  _DocumentDiffResponse instance,
) => <String, dynamic>{
  'public_id': instance.publicId,
  'representation': instance.representation,
  'format': instance.format,
  'from': instance.from,
  'to': instance.to,
  'current_version': instance.currentVersion,
  'tags': instance.tags,
  'status': instance.status,
  'identical': instance.identicalValue,
  'markup_only': instance.markupOnly,
  'unshown_markup': instance.unshownMarkup,
  'unified': instance.unified,
  'truncated': instance.truncated,
  'truncated_by': instance.truncatedBy,
  'published_version': instance.publishedVersion,
  'converter_v': instance.converterV,
  'slug': instance.slug,
  'superseded_by': instance.supersededBy,
  'added': instance.added,
  'removed': instance.removed,
  'unsanitized': instance.unsanitized,
};

_DocumentLinksResponse _$DocumentLinksResponseFromJson(
  Map<String, dynamic> json,
) => _DocumentLinksResponse(
  publicId: json['public_id'] as String,
  backlinks: (json['backlinks'] as List<dynamic>)
      .map((e) => DocumentListing.fromJson(e as Map<String, dynamic>))
      .toList(),
  outbound: (json['outbound'] as List<dynamic>)
      .map((e) => OutboundLink.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DocumentLinksResponseToJson(
  _DocumentLinksResponse instance,
) => <String, dynamic>{
  'public_id': instance.publicId,
  'backlinks': instance.backlinks,
  'outbound': instance.outbound,
};

_DocumentListing _$DocumentListingFromJson(Map<String, dynamic> json) =>
    _DocumentListing(
      publicId: json['public_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdByKind: json['created_by_kind'] as String,
      openNotesForAgent: (json['open_notes_for_agent'] as num).toInt(),
      openNotesForOperator: (json['open_notes_for_operator'] as num).toInt(),
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      status: json['status'] as String,
      visibility: json['visibility'] as String,
      currentVer: (json['current_ver'] as num?)?.toInt(),
      currentVersionAt: json['current_version_at'] == null
          ? null
          : DateTime.parse(json['current_version_at'] as String),
      createdById: json['created_by_id'] as String?,
      createdByName: json['created_by_name'] as String?,
      currentAuthorKind: json['current_author_kind'] as String?,
      currentAuthorId: json['current_author_id'] as String?,
      currentAuthorName: json['current_author_name'] as String?,
      currentAuthorClientId: json['current_author_client_id'] as String?,
      currentSize: (json['current_size'] as num?)?.toInt(),
      currentSourceSha256: json['current_source_sha256'] as String?,
      publishedVer: (json['published_ver'] as num?)?.toInt(),
      publishedSourceSha256: json['published_source_sha256'] as String?,
      currentScriptProfile: json['current_script_profile'] as String?,
      publishedScriptProfile: json['published_script_profile'] as String?,
      lastNoteAt: json['last_note_at'] == null
          ? null
          : DateTime.parse(json['last_note_at'] as String),
      revokedAt: json['revoked_at'] == null
          ? null
          : DateTime.parse(json['revoked_at'] as String),
      title: json['title'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      supersededBy: json['superseded_by'] as String?,
    );

Map<String, dynamic> _$DocumentListingToJson(_DocumentListing instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'created_by_kind': instance.createdByKind,
      'open_notes_for_agent': instance.openNotesForAgent,
      'open_notes_for_operator': instance.openNotesForOperator,
      'tags': instance.tags,
      'status': instance.status,
      'visibility': instance.visibility,
      'current_ver': instance.currentVer,
      'current_version_at': instance.currentVersionAt?.toIso8601String(),
      'created_by_id': instance.createdById,
      'created_by_name': instance.createdByName,
      'current_author_kind': instance.currentAuthorKind,
      'current_author_id': instance.currentAuthorId,
      'current_author_name': instance.currentAuthorName,
      'current_author_client_id': instance.currentAuthorClientId,
      'current_size': instance.currentSize,
      'current_source_sha256': instance.currentSourceSha256,
      'published_ver': instance.publishedVer,
      'published_source_sha256': instance.publishedSourceSha256,
      'current_script_profile': instance.currentScriptProfile,
      'published_script_profile': instance.publishedScriptProfile,
      'last_note_at': instance.lastNoteAt?.toIso8601String(),
      'revoked_at': instance.revokedAt?.toIso8601String(),
      'title': instance.title,
      'description': instance.description,
      'slug': instance.slug,
      'superseded_by': instance.supersededBy,
    };

_OutboundLink _$OutboundLinkFromJson(Map<String, dynamic> json) =>
    _OutboundLink(
      kind: json['kind'] as String,
      value: json['value'] as String,
      state: json['state'] as String,
      targetPublicId: json['target_public_id'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$OutboundLinkToJson(_OutboundLink instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'value': instance.value,
      'state': instance.state,
      'target_public_id': instance.targetPublicId,
      'title': instance.title,
    };

_HealthzResponse _$HealthzResponseFromJson(Map<String, dynamic> json) =>
    _HealthzResponse(
      ok: json['ok'] as bool,
      service: json['service'] as String,
      sanitizerVersion: json['sanitizer_version'] as String,
      storageCapBytes: (json['storage_cap_bytes'] as num).toInt(),
      openapi: json['openapi'] as String,
      docs: json['docs'] as String,
      mcp: json['mcp'] as String,
      llms: json['llms'] as String,
      cors: HealthzResponseCors.fromJson(json['cors'] as Map<String, dynamic>),
      contentOrigin: HealthzResponseContentOrigin.fromJson(
        json['content_origin'] as Map<String, dynamic>,
      ),
      d1: HealthzResponseD1.fromJson(json['d1'] as Map<String, dynamic>),
      r2: HealthzResponseR2.fromJson(json['r2'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HealthzResponseToJson(_HealthzResponse instance) =>
    <String, dynamic>{
      'ok': instance.ok,
      'service': instance.service,
      'sanitizer_version': instance.sanitizerVersion,
      'storage_cap_bytes': instance.storageCapBytes,
      'openapi': instance.openapi,
      'docs': instance.docs,
      'mcp': instance.mcp,
      'llms': instance.llms,
      'cors': instance.cors,
      'content_origin': instance.contentOrigin,
      'd1': instance.d1,
      'r2': instance.r2,
    };

_HealthzResponseCors _$HealthzResponseCorsFromJson(Map<String, dynamic> json) =>
    _HealthzResponseCors(
      enabled: json['enabled'] as bool,
      allowedOriginCount: (json['allowed_origin_count'] as num).toInt(),
      requestOriginAllowed: json['request_origin_allowed'] as bool,
      requestOrigin: json['request_origin'] as String?,
    );

Map<String, dynamic> _$HealthzResponseCorsToJson(
  _HealthzResponseCors instance,
) => <String, dynamic>{
  'enabled': instance.enabled,
  'allowed_origin_count': instance.allowedOriginCount,
  'request_origin_allowed': instance.requestOriginAllowed,
  'request_origin': instance.requestOrigin,
};

_HealthzResponseContentOrigin _$HealthzResponseContentOriginFromJson(
  Map<String, dynamic> json,
) => _HealthzResponseContentOrigin(
  mode: json['mode'] as String,
  documentScripts: json['document_scripts'] as bool,
  reason: json['reason'] as String?,
  appOrigin: json['app_origin'] as String?,
  contentOrigin: json['content_origin'] as String?,
);

Map<String, dynamic> _$HealthzResponseContentOriginToJson(
  _HealthzResponseContentOrigin instance,
) => <String, dynamic>{
  'mode': instance.mode,
  'document_scripts': instance.documentScripts,
  'reason': instance.reason,
  'app_origin': instance.appOrigin,
  'content_origin': instance.contentOrigin,
};

_HealthzResponseD1 _$HealthzResponseD1FromJson(Map<String, dynamic> json) =>
    _HealthzResponseD1(
      documents: (json['documents'] as num?)?.toInt(),
      agents: (json['agents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$HealthzResponseD1ToJson(_HealthzResponseD1 instance) =>
    <String, dynamic>{
      'documents': instance.documents,
      'agents': instance.agents,
    };

_HealthzResponseR2 _$HealthzResponseR2FromJson(Map<String, dynamic> json) =>
    _HealthzResponseR2(
      bucketReachable: json['bucket_reachable'] as bool,
      sampleObjectCount: (json['sample_object_count'] as num).toInt(),
    );

Map<String, dynamic> _$HealthzResponseR2ToJson(_HealthzResponseR2 instance) =>
    <String, dynamic>{
      'bucket_reachable': instance.bucketReachable,
      'sample_object_count': instance.sampleObjectCount,
    };

_LinksBackfillResponse _$LinksBackfillResponseFromJson(
  Map<String, dynamic> json,
) => _LinksBackfillResponse(
  scanned: (json['scanned'] as num).toInt(),
  updated: (json['updated'] as num).toInt(),
  links: (json['links'] as num).toInt(),
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$LinksBackfillResponseToJson(
  _LinksBackfillResponse instance,
) => <String, dynamic>{
  'scanned': instance.scanned,
  'updated': instance.updated,
  'links': instance.links,
  'next_cursor': instance.nextCursor,
};

_ListAgentKeysResponse _$ListAgentKeysResponseFromJson(
  Map<String, dynamic> json,
) => _ListAgentKeysResponse(
  agentId: json['agent_id'] as String,
  name: json['name'] as String,
  keys: (json['keys'] as List<dynamic>)
      .map((e) => AgentKey.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$ListAgentKeysResponseToJson(
  _ListAgentKeysResponse instance,
) => <String, dynamic>{
  'agent_id': instance.agentId,
  'name': instance.name,
  'keys': instance.keys,
  'next_cursor': instance.nextCursor,
};

_AgentKey _$AgentKeyFromJson(Map<String, dynamic> json) => _AgentKey(
  id: json['id'] as String,
  keyPrefix: json['key_prefix'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  expired: json['expired'] as bool,
  revokedAt: json['revoked_at'] == null
      ? null
      : DateTime.parse(json['revoked_at'] as String),
  expiresAt: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
);

Map<String, dynamic> _$AgentKeyToJson(_AgentKey instance) => <String, dynamic>{
  'id': instance.id,
  'key_prefix': instance.keyPrefix,
  'created_at': instance.createdAt.toIso8601String(),
  'expired': instance.expired,
  'revoked_at': instance.revokedAt?.toIso8601String(),
  'expires_at': instance.expiresAt?.toIso8601String(),
};

_ListAgentsResponse _$ListAgentsResponseFromJson(Map<String, dynamic> json) =>
    _ListAgentsResponse(
      agents: (json['agents'] as List<dynamic>)
          .map((e) => AgentListing.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$ListAgentsResponseToJson(_ListAgentsResponse instance) =>
    <String, dynamic>{
      'agents': instance.agents,
      'next_cursor': instance.nextCursor,
    };

_AgentListing _$AgentListingFromJson(Map<String, dynamic> json) =>
    _AgentListing(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      activeKeys: (json['active_keys'] as num).toInt(),
      totalKeys: (json['total_keys'] as num).toInt(),
      liveDocs: (json['live_docs'] as num).toInt(),
    );

Map<String, dynamic> _$AgentListingToJson(_AgentListing instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'created_at': instance.createdAt.toIso8601String(),
      'active_keys': instance.activeKeys,
      'total_keys': instance.totalKeys,
      'live_docs': instance.liveDocs,
    };

_ListAuditResponse _$ListAuditResponseFromJson(Map<String, dynamic> json) =>
    _ListAuditResponse(
      events: (json['events'] as List<dynamic>)
          .map((e) => AuditEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$ListAuditResponseToJson(_ListAuditResponse instance) =>
    <String, dynamic>{
      'events': instance.events,
      'next_cursor': instance.nextCursor,
    };

_ListDocumentsResponse _$ListDocumentsResponseFromJson(
  Map<String, dynamic> json,
) => _ListDocumentsResponse(
  documents: (json['documents'] as List<dynamic>)
      .map((e) => DocumentListing.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$ListDocumentsResponseToJson(
  _ListDocumentsResponse instance,
) => <String, dynamic>{
  'documents': instance.documents,
  'next_cursor': instance.nextCursor,
};

_ListNotesResponse _$ListNotesResponseFromJson(Map<String, dynamic> json) =>
    _ListNotesResponse(
      publicId: json['public_id'] as String,
      state: json['state'] as String,
      openNotesForAgent: (json['open_notes_for_agent'] as num).toInt(),
      openNotesForOperator: (json['open_notes_for_operator'] as num).toInt(),
      notesUntrusted: json['notes_untrusted'] as bool,
      notes: (json['notes'] as List<dynamic>)
          .map((e) => DocumentNote.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$ListNotesResponseToJson(_ListNotesResponse instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'state': instance.state,
      'open_notes_for_agent': instance.openNotesForAgent,
      'open_notes_for_operator': instance.openNotesForOperator,
      'notes_untrusted': instance.notesUntrusted,
      'notes': instance.notes,
      'next_cursor': instance.nextCursor,
    };

_ListOAuthClientsResponse _$ListOAuthClientsResponseFromJson(
  Map<String, dynamic> json,
) => _ListOAuthClientsResponse(
  clients: (json['clients'] as List<dynamic>)
      .map((e) => OAuthClientSummary.fromJson(e as Map<String, dynamic>))
      .toList(),
  counts: ListOAuthClientsResponseCounts.fromJson(
    json['counts'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$ListOAuthClientsResponseToJson(
  _ListOAuthClientsResponse instance,
) => <String, dynamic>{'clients': instance.clients, 'counts': instance.counts};

_OAuthClientSummary _$OAuthClientSummaryFromJson(Map<String, dynamic> json) =>
    _OAuthClientSummary(
      clientId: json['client_id'] as String,
      bound: json['bound'] as bool,
      kvStatus: json['kv_status'] as String,
      redirectUris: (json['redirect_uris'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      activeGrants: (json['active_grants'] as num).toInt(),
      hasNonExpiringGrant: json['has_non_expiring_grant'] as bool,
      agentId: json['agent_id'] as String?,
      agentName: json['agent_name'] as String?,
      boundAt: json['bound_at'] == null
          ? null
          : DateTime.parse(json['bound_at'] as String),
      clientName: json['client_name'] as String?,
      tokenEndpointAuthMethod: json['token_endpoint_auth_method'] as String?,
      registeredAt: json['registered_at'] == null
          ? null
          : DateTime.parse(json['registered_at'] as String),
      earliestGrantExpiresAt: json['earliest_grant_expires_at'] == null
          ? null
          : DateTime.parse(json['earliest_grant_expires_at'] as String),
    );

Map<String, dynamic> _$OAuthClientSummaryToJson(_OAuthClientSummary instance) =>
    <String, dynamic>{
      'client_id': instance.clientId,
      'bound': instance.bound,
      'kv_status': instance.kvStatus,
      'redirect_uris': instance.redirectUris,
      'active_grants': instance.activeGrants,
      'has_non_expiring_grant': instance.hasNonExpiringGrant,
      'agent_id': instance.agentId,
      'agent_name': instance.agentName,
      'bound_at': instance.boundAt?.toIso8601String(),
      'client_name': instance.clientName,
      'token_endpoint_auth_method': instance.tokenEndpointAuthMethod,
      'registered_at': instance.registeredAt?.toIso8601String(),
      'earliest_grant_expires_at': instance.earliestGrantExpiresAt
          ?.toIso8601String(),
    };

_ListOAuthClientsResponseCounts _$ListOAuthClientsResponseCountsFromJson(
  Map<String, dynamic> json,
) => _ListOAuthClientsResponseCounts(
  total: (json['total'] as num).toInt(),
  bound: (json['bound'] as num).toInt(),
  unbound: (json['unbound'] as num).toInt(),
  expiredInKv: (json['expired_in_kv'] as num).toInt(),
);

Map<String, dynamic> _$ListOAuthClientsResponseCountsToJson(
  _ListOAuthClientsResponseCounts instance,
) => <String, dynamic>{
  'total': instance.total,
  'bound': instance.bound,
  'unbound': instance.unbound,
  'expired_in_kv': instance.expiredInKv,
};

_ListVersionsResponse _$ListVersionsResponseFromJson(
  Map<String, dynamic> json,
) => _ListVersionsResponse(
  publicId: json['public_id'] as String,
  currentVer: (json['current_ver'] as num).toInt(),
  versions: (json['versions'] as List<dynamic>)
      .map((e) => VersionListing.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ListVersionsResponseToJson(
  _ListVersionsResponse instance,
) => <String, dynamic>{
  'public_id': instance.publicId,
  'current_ver': instance.currentVer,
  'versions': instance.versions,
};

_VersionListing _$VersionListingFromJson(Map<String, dynamic> json) =>
    _VersionListing(
      versionNo: (json['version_no'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      sizeBytes: (json['size_bytes'] as num).toInt(),
      sanitizerV: json['sanitizer_v'] as String,
      sourceFormat: json['source_format'] as String,
      scriptProfile: json['script_profile'] as String,
      isCurrent: json['is_current'] as bool,
      isPublished: json['is_published'] as bool,
      sourcePresent: json['source_present'] as bool,
      authorKind: json['author_kind'] as String,
      sourceSizeBytes: (json['source_size_bytes'] as num?)?.toInt(),
      title: json['title'] as String?,
      sourceSha256: json['source_sha256'] as String?,
      authorId: json['author_id'] as String?,
      authorName: json['author_name'] as String?,
      authorClientId: json['author_client_id'] as String?,
    );

Map<String, dynamic> _$VersionListingToJson(_VersionListing instance) =>
    <String, dynamic>{
      'version_no': instance.versionNo,
      'created_at': instance.createdAt.toIso8601String(),
      'size_bytes': instance.sizeBytes,
      'sanitizer_v': instance.sanitizerV,
      'source_format': instance.sourceFormat,
      'script_profile': instance.scriptProfile,
      'is_current': instance.isCurrent,
      'is_published': instance.isPublished,
      'source_present': instance.sourcePresent,
      'author_kind': instance.authorKind,
      'source_size_bytes': instance.sourceSizeBytes,
      'title': instance.title,
      'source_sha256': instance.sourceSha256,
      'author_id': instance.authorId,
      'author_name': instance.authorName,
      'author_client_id': instance.authorClientId,
    };

_MintAgentKeyResponse _$MintAgentKeyResponseFromJson(
  Map<String, dynamic> json,
) => _MintAgentKeyResponse(
  agentId: json['agent_id'] as String,
  keyId: json['key_id'] as String,
  key: json['key'] as String,
  note: json['note'] as String,
);

Map<String, dynamic> _$MintAgentKeyResponseToJson(
  _MintAgentKeyResponse instance,
) => <String, dynamic>{
  'agent_id': instance.agentId,
  'key_id': instance.keyId,
  'key': instance.key,
  'note': instance.note,
};

_OrphanDocumentsResponse _$OrphanDocumentsResponseFromJson(
  Map<String, dynamic> json,
) => _OrphanDocumentsResponse(
  documents: (json['documents'] as List<dynamic>)
      .map((e) => DocumentListing.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$OrphanDocumentsResponseToJson(
  _OrphanDocumentsResponse instance,
) => <String, dynamic>{'documents': instance.documents};

_PackDocument _$PackDocumentFromJson(Map<String, dynamic> json) =>
    _PackDocument(
      publicId: json['public_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdByKind: json['created_by_kind'] as String,
      openNotesForAgent: (json['open_notes_for_agent'] as num).toInt(),
      openNotesForOperator: (json['open_notes_for_operator'] as num).toInt(),
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      status: json['status'] as String,
      visibility: json['visibility'] as String,
      content: json['content'] as String,
      format: json['format'] as String,
      converterV: json['converter_v'] as String,
      version: (json['version'] as num).toInt(),
      currentVer: (json['current_ver'] as num?)?.toInt(),
      currentVersionAt: json['current_version_at'] == null
          ? null
          : DateTime.parse(json['current_version_at'] as String),
      createdById: json['created_by_id'] as String?,
      createdByName: json['created_by_name'] as String?,
      currentAuthorKind: json['current_author_kind'] as String?,
      currentAuthorId: json['current_author_id'] as String?,
      currentAuthorName: json['current_author_name'] as String?,
      currentAuthorClientId: json['current_author_client_id'] as String?,
      currentSize: (json['current_size'] as num?)?.toInt(),
      currentSourceSha256: json['current_source_sha256'] as String?,
      publishedVer: (json['published_ver'] as num?)?.toInt(),
      publishedSourceSha256: json['published_source_sha256'] as String?,
      currentScriptProfile: json['current_script_profile'] as String?,
      publishedScriptProfile: json['published_script_profile'] as String?,
      lastNoteAt: json['last_note_at'] == null
          ? null
          : DateTime.parse(json['last_note_at'] as String),
      revokedAt: json['revoked_at'] == null
          ? null
          : DateTime.parse(json['revoked_at'] as String),
      title: json['title'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      supersededBy: json['superseded_by'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      matchedField: json['matched_field'] as String?,
      snippet: json['snippet'] as String?,
      tier: json['tier'] as String?,
      hint: json['hint'] as String?,
    );

Map<String, dynamic> _$PackDocumentToJson(_PackDocument instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'created_by_kind': instance.createdByKind,
      'open_notes_for_agent': instance.openNotesForAgent,
      'open_notes_for_operator': instance.openNotesForOperator,
      'tags': instance.tags,
      'status': instance.status,
      'visibility': instance.visibility,
      'content': instance.content,
      'format': instance.format,
      'converter_v': instance.converterV,
      'version': instance.version,
      'current_ver': instance.currentVer,
      'current_version_at': instance.currentVersionAt?.toIso8601String(),
      'created_by_id': instance.createdById,
      'created_by_name': instance.createdByName,
      'current_author_kind': instance.currentAuthorKind,
      'current_author_id': instance.currentAuthorId,
      'current_author_name': instance.currentAuthorName,
      'current_author_client_id': instance.currentAuthorClientId,
      'current_size': instance.currentSize,
      'current_source_sha256': instance.currentSourceSha256,
      'published_ver': instance.publishedVer,
      'published_source_sha256': instance.publishedSourceSha256,
      'current_script_profile': instance.currentScriptProfile,
      'published_script_profile': instance.publishedScriptProfile,
      'last_note_at': instance.lastNoteAt?.toIso8601String(),
      'revoked_at': instance.revokedAt?.toIso8601String(),
      'title': instance.title,
      'description': instance.description,
      'slug': instance.slug,
      'superseded_by': instance.supersededBy,
      'score': instance.score,
      'matched_field': instance.matchedField,
      'snippet': instance.snippet,
      'tier': instance.tier,
      'hint': instance.hint,
    };

_PackInfo _$PackInfoFromJson(Map<String, dynamic> json) => _PackInfo(
  source: json['source'] as String,
  budgetBytes: (json['budget_bytes'] as num).toInt(),
  maxDocuments: (json['max_documents'] as num).toInt(),
  usedBytes: (json['used_bytes'] as num).toInt(),
  query: json['query'] as String?,
  root: json['root'] == null
      ? null
      : PackRoot.fromJson(json['root'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PackInfoToJson(_PackInfo instance) => <String, dynamic>{
  'source': instance.source,
  'budget_bytes': instance.budgetBytes,
  'max_documents': instance.maxDocuments,
  'used_bytes': instance.usedBytes,
  'query': instance.query,
  'root': instance.root,
};

_PackRoot _$PackRootFromJson(Map<String, dynamic> json) => _PackRoot(
  publicId: json['public_id'] as String,
  content: json['content'] as String,
  format: json['format'] as String,
  slug: json['slug'] as String?,
  title: json['title'] as String?,
);

Map<String, dynamic> _$PackRootToJson(_PackRoot instance) => <String, dynamic>{
  'public_id': instance.publicId,
  'content': instance.content,
  'format': instance.format,
  'slug': instance.slug,
  'title': instance.title,
};

_PackOmitted _$PackOmittedFromJson(Map<String, dynamic> json) => _PackOmitted(
  ref: json['ref'] as String,
  reason: json['reason'] as String,
  publicId: json['public_id'] as String?,
  title: json['title'] as String?,
  sizeBytes: (json['size_bytes'] as num?)?.toInt(),
  supersededBy: json['superseded_by'] as String?,
  hint: json['hint'] as String?,
);

Map<String, dynamic> _$PackOmittedToJson(_PackOmitted instance) =>
    <String, dynamic>{
      'ref': instance.ref,
      'reason': instance.reason,
      'public_id': instance.publicId,
      'title': instance.title,
      'size_bytes': instance.sizeBytes,
      'superseded_by': instance.supersededBy,
      'hint': instance.hint,
    };

_PackResponse _$PackResponseFromJson(Map<String, dynamic> json) =>
    _PackResponse(
      pack: PackInfo.fromJson(json['pack'] as Map<String, dynamic>),
      documents: (json['documents'] as List<dynamic>)
          .map((e) => PackDocument.fromJson(e as Map<String, dynamic>))
          .toList(),
      omitted: (json['omitted'] as List<dynamic>)
          .map((e) => PackOmitted.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PackResponseToJson(_PackResponse instance) =>
    <String, dynamic>{
      'pack': instance.pack,
      'documents': instance.documents,
      'omitted': instance.omitted,
    };

_PromoteResponse _$PromoteResponseFromJson(Map<String, dynamic> json) =>
    _PromoteResponse(
      publicId: json['public_id'] as String,
      publishedVer: (json['published_ver'] as num).toInt(),
    );

Map<String, dynamic> _$PromoteResponseToJson(_PromoteResponse instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'published_ver': instance.publishedVer,
    };

_PruneKeysResponse _$PruneKeysResponseFromJson(Map<String, dynamic> json) =>
    _PruneKeysResponse(
      mode: json['mode'] as String,
      dryRun: json['dry_run'] as bool,
      matched: (json['matched'] as num).toInt(),
      deleted: (json['deleted'] as num).toInt(),
    );

Map<String, dynamic> _$PruneKeysResponseToJson(_PruneKeysResponse instance) =>
    <String, dynamic>{
      'mode': instance.mode,
      'dry_run': instance.dryRun,
      'matched': instance.matched,
      'deleted': instance.deleted,
    };

_PruneOAuthClientsResponse _$PruneOAuthClientsResponseFromJson(
  Map<String, dynamic> json,
) => _PruneOAuthClientsResponse(
  mode: json['mode'] as String,
  dryRun: json['dry_run'] as bool,
  matched: (json['matched'] as num).toInt(),
  deleted: (json['deleted'] as num).toInt(),
  grantsPurged: (json['grants_purged'] as num).toInt(),
  tokensPurged: (json['tokens_purged'] as num).toInt(),
);

Map<String, dynamic> _$PruneOAuthClientsResponseToJson(
  _PruneOAuthClientsResponse instance,
) => <String, dynamic>{
  'mode': instance.mode,
  'dry_run': instance.dryRun,
  'matched': instance.matched,
  'deleted': instance.deleted,
  'grants_purged': instance.grantsPurged,
  'tokens_purged': instance.tokensPurged,
};

_ReadSourceResponse _$ReadSourceResponseFromJson(Map<String, dynamic> json) =>
    _ReadSourceResponse(
      source: json['source'] as String,
      sourceFormat: json['source_format'] as String,
      scriptProfile: json['script_profile'] as String,
      versionNo: (json['version_no'] as num).toInt(),
      sanitizerV: json['sanitizer_v'] as String,
      stripped: (json['stripped'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      willNotRender: (json['will_not_render'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      status: json['status'] as String,
      unsanitized: json['unsanitized'] as bool,
      sourceSha256: json['source_sha256'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      supersededBy: json['superseded_by'] as String?,
    );

Map<String, dynamic> _$ReadSourceResponseToJson(_ReadSourceResponse instance) =>
    <String, dynamic>{
      'source': instance.source,
      'source_format': instance.sourceFormat,
      'script_profile': instance.scriptProfile,
      'version_no': instance.versionNo,
      'sanitizer_v': instance.sanitizerV,
      'stripped': instance.stripped,
      'will_not_render': instance.willNotRender,
      'tags': instance.tags,
      'status': instance.status,
      'unsanitized': instance.unsanitized,
      'source_sha256': instance.sourceSha256,
      'title': instance.title,
      'description': instance.description,
      'slug': instance.slug,
      'superseded_by': instance.supersededBy,
    };

_ReadTextResponse _$ReadTextResponseFromJson(Map<String, dynamic> json) =>
    _ReadTextResponse(
      text: json['text'] as String,
      versionNo: (json['version_no'] as num).toInt(),
      sanitizerV: json['sanitizer_v'] as String,
      converterV: json['converter_v'] as String,
      scriptProfile: json['script_profile'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      status: json['status'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      supersededBy: json['superseded_by'] as String?,
    );

Map<String, dynamic> _$ReadTextResponseToJson(_ReadTextResponse instance) =>
    <String, dynamic>{
      'text': instance.text,
      'version_no': instance.versionNo,
      'sanitizer_v': instance.sanitizerV,
      'converter_v': instance.converterV,
      'script_profile': instance.scriptProfile,
      'tags': instance.tags,
      'status': instance.status,
      'title': instance.title,
      'description': instance.description,
      'slug': instance.slug,
      'superseded_by': instance.supersededBy,
    };

_RedirectTarget _$RedirectTargetFromJson(Map<String, dynamic> json) =>
    _RedirectTarget(
      publicId: json['public_id'] as String,
      slug: json['slug'] as String?,
      title: json['title'] as String?,
    );

Map<String, dynamic> _$RedirectTargetToJson(_RedirectTarget instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'slug': instance.slug,
      'title': instance.title,
    };

_ReleaseSlugTombstoneResponse _$ReleaseSlugTombstoneResponseFromJson(
  Map<String, dynamic> json,
) => _ReleaseSlugTombstoneResponse(
  released: json['released'] as bool,
  slug: json['slug'] as String,
);

Map<String, dynamic> _$ReleaseSlugTombstoneResponseToJson(
  _ReleaseSlugTombstoneResponse instance,
) => <String, dynamic>{'released': instance.released, 'slug': instance.slug};

_ResolveNoteResponse _$ResolveNoteResponseFromJson(Map<String, dynamic> json) =>
    _ResolveNoteResponse(
      publicId: json['public_id'] as String,
      openNotesForAgent: (json['open_notes_for_agent'] as num).toInt(),
      openNotesForOperator: (json['open_notes_for_operator'] as num).toInt(),
      noteId: json['note_id'] as String,
      resolvedAt: DateTime.parse(json['resolved_at'] as String),
    );

Map<String, dynamic> _$ResolveNoteResponseToJson(
  _ResolveNoteResponse instance,
) => <String, dynamic>{
  'public_id': instance.publicId,
  'open_notes_for_agent': instance.openNotesForAgent,
  'open_notes_for_operator': instance.openNotesForOperator,
  'note_id': instance.noteId,
  'resolved_at': instance.resolvedAt.toIso8601String(),
};

_RestoreReport _$RestoreReportFromJson(Map<String, dynamic> json) =>
    _RestoreReport(
      mode: json['mode'] as String,
      onConflict: json['on_conflict'] as String,
      ok: json['ok'] as bool,
      records: (json['records'] as num).toInt(),
      documentLinks: (json['document_links'] as num).toInt(),
      outcomes: (json['outcomes'] as List<dynamic>)
          .map((e) => RestoreReportOutcomes.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: RestoreReportSummary.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      aborted: json['aborted'] as String?,
    );

Map<String, dynamic> _$RestoreReportToJson(_RestoreReport instance) =>
    <String, dynamic>{
      'mode': instance.mode,
      'on_conflict': instance.onConflict,
      'ok': instance.ok,
      'records': instance.records,
      'document_links': instance.documentLinks,
      'outcomes': instance.outcomes,
      'summary': instance.summary,
      'aborted': instance.aborted,
    };

_RestoreReportOutcomes _$RestoreReportOutcomesFromJson(
  Map<String, dynamic> json,
) => _RestoreReportOutcomes(
  line: (json['line'] as num).toInt(),
  action: json['action'] as String,
  kind: json['kind'] as String?,
  key: json['key'] as String?,
  reason: json['reason'] as String?,
  notes: (json['notes'] as List<dynamic>?)?.map((e) => e as String).toList(),
);

Map<String, dynamic> _$RestoreReportOutcomesToJson(
  _RestoreReportOutcomes instance,
) => <String, dynamic>{
  'line': instance.line,
  'action': instance.action,
  'kind': instance.kind,
  'key': instance.key,
  'reason': instance.reason,
  'notes': instance.notes,
};

_RestoreReportSummary _$RestoreReportSummaryFromJson(
  Map<String, dynamic> json,
) => _RestoreReportSummary(
  create: (json['create'] as num).toInt(),
  replace: (json['replace'] as num).toInt(),
  skip: (json['skip'] as num).toInt(),
  corrupt: (json['corrupt'] as num).toInt(),
  sourceUnavailable: (json['source_unavailable'] as num).toInt(),
  missingDependency: (json['missing_dependency'] as num).toInt(),
  rejected: (json['rejected'] as num).toInt(),
  invalid: (json['invalid'] as num).toInt(),
  failed: (json['failed'] as num).toInt(),
);

Map<String, dynamic> _$RestoreReportSummaryToJson(
  _RestoreReportSummary instance,
) => <String, dynamic>{
  'create': instance.create,
  'replace': instance.replace,
  'skip': instance.skip,
  'corrupt': instance.corrupt,
  'source_unavailable': instance.sourceUnavailable,
  'missing_dependency': instance.missingDependency,
  'rejected': instance.rejected,
  'invalid': instance.invalid,
  'failed': instance.failed,
};

_RestoreResponse _$RestoreResponseFromJson(Map<String, dynamic> json) =>
    _RestoreResponse(
      publicId: json['public_id'] as String,
      url: json['url'] as String,
      version: (json['version'] as num).toInt(),
      unchanged: json['unchanged'] as bool,
      sizeBytes: (json['size_bytes'] as num).toInt(),
      sanitizerV: json['sanitizer_v'] as String,
      modified: json['modified'] as bool,
      stripped: (json['stripped'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      willNotRender: (json['will_not_render'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      scriptProfile: json['script_profile'] as String,
      visibility: json['visibility'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      restoredFrom: (json['restored_from'] as num).toInt(),
      sourceSha256: json['source_sha256'] as String?,
      publishedVersion: (json['published_version'] as num?)?.toInt(),
      title: json['title'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
    );

Map<String, dynamic> _$RestoreResponseToJson(_RestoreResponse instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'url': instance.url,
      'version': instance.version,
      'unchanged': instance.unchanged,
      'size_bytes': instance.sizeBytes,
      'sanitizer_v': instance.sanitizerV,
      'modified': instance.modified,
      'stripped': instance.stripped,
      'will_not_render': instance.willNotRender,
      'script_profile': instance.scriptProfile,
      'visibility': instance.visibility,
      'tags': instance.tags,
      'restored_from': instance.restoredFrom,
      'source_sha256': instance.sourceSha256,
      'published_version': instance.publishedVersion,
      'title': instance.title,
      'description': instance.description,
      'slug': instance.slug,
    };

_RevokeAgentResponse _$RevokeAgentResponseFromJson(Map<String, dynamic> json) =>
    _RevokeAgentResponse(
      revoked: json['revoked'] as bool,
      agentId: json['agent_id'] as String,
      keysRevoked: (json['keys_revoked'] as num).toInt(),
      oauthClientsDeleted: (json['oauth_clients_deleted'] as num).toInt(),
    );

Map<String, dynamic> _$RevokeAgentResponseToJson(
  _RevokeAgentResponse instance,
) => <String, dynamic>{
  'revoked': instance.revoked,
  'agent_id': instance.agentId,
  'keys_revoked': instance.keysRevoked,
  'oauth_clients_deleted': instance.oauthClientsDeleted,
};

_RevokeKeyResponse _$RevokeKeyResponseFromJson(Map<String, dynamic> json) =>
    _RevokeKeyResponse(
      revoked: json['revoked'] as bool,
      keyId: json['key_id'] as String,
      agentId: json['agent_id'] as String,
      keyPrefix: json['key_prefix'] as String,
    );

Map<String, dynamic> _$RevokeKeyResponseToJson(_RevokeKeyResponse instance) =>
    <String, dynamic>{
      'revoked': instance.revoked,
      'key_id': instance.keyId,
      'agent_id': instance.agentId,
      'key_prefix': instance.keyPrefix,
    };

_RevokeResponse _$RevokeResponseFromJson(Map<String, dynamic> json) =>
    _RevokeResponse(
      revoked: json['revoked'] as bool,
      publicId: json['public_id'] as String,
      r2ObjectsPurged: (json['r2_objects_purged'] as num).toInt(),
    );

Map<String, dynamic> _$RevokeResponseToJson(_RevokeResponse instance) =>
    <String, dynamic>{
      'revoked': instance.revoked,
      'public_id': instance.publicId,
      'r2_objects_purged': instance.r2ObjectsPurged,
    };

_SearchDocumentsResponse _$SearchDocumentsResponseFromJson(
  Map<String, dynamic> json,
) => _SearchDocumentsResponse(
  documents: (json['documents'] as List<dynamic>)
      .map((e) => SearchHit.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SearchDocumentsResponseToJson(
  _SearchDocumentsResponse instance,
) => <String, dynamic>{'documents': instance.documents};

_SearchHit _$SearchHitFromJson(Map<String, dynamic> json) => _SearchHit(
  publicId: json['public_id'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  createdByKind: json['created_by_kind'] as String,
  openNotesForAgent: (json['open_notes_for_agent'] as num).toInt(),
  openNotesForOperator: (json['open_notes_for_operator'] as num).toInt(),
  tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
  status: json['status'] as String,
  visibility: json['visibility'] as String,
  score: (json['score'] as num).toDouble(),
  matchedField: json['matched_field'] as String,
  snippet: json['snippet'] as String,
  currentVer: (json['current_ver'] as num?)?.toInt(),
  currentVersionAt: json['current_version_at'] == null
      ? null
      : DateTime.parse(json['current_version_at'] as String),
  createdById: json['created_by_id'] as String?,
  createdByName: json['created_by_name'] as String?,
  currentAuthorKind: json['current_author_kind'] as String?,
  currentAuthorId: json['current_author_id'] as String?,
  currentAuthorName: json['current_author_name'] as String?,
  currentAuthorClientId: json['current_author_client_id'] as String?,
  currentSize: (json['current_size'] as num?)?.toInt(),
  currentSourceSha256: json['current_source_sha256'] as String?,
  publishedVer: (json['published_ver'] as num?)?.toInt(),
  publishedSourceSha256: json['published_source_sha256'] as String?,
  currentScriptProfile: json['current_script_profile'] as String?,
  publishedScriptProfile: json['published_script_profile'] as String?,
  lastNoteAt: json['last_note_at'] == null
      ? null
      : DateTime.parse(json['last_note_at'] as String),
  revokedAt: json['revoked_at'] == null
      ? null
      : DateTime.parse(json['revoked_at'] as String),
  title: json['title'] as String?,
  description: json['description'] as String?,
  slug: json['slug'] as String?,
  supersededBy: json['superseded_by'] as String?,
);

Map<String, dynamic> _$SearchHitToJson(_SearchHit instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'created_by_kind': instance.createdByKind,
      'open_notes_for_agent': instance.openNotesForAgent,
      'open_notes_for_operator': instance.openNotesForOperator,
      'tags': instance.tags,
      'status': instance.status,
      'visibility': instance.visibility,
      'score': instance.score,
      'matched_field': instance.matchedField,
      'snippet': instance.snippet,
      'current_ver': instance.currentVer,
      'current_version_at': instance.currentVersionAt?.toIso8601String(),
      'created_by_id': instance.createdById,
      'created_by_name': instance.createdByName,
      'current_author_kind': instance.currentAuthorKind,
      'current_author_id': instance.currentAuthorId,
      'current_author_name': instance.currentAuthorName,
      'current_author_client_id': instance.currentAuthorClientId,
      'current_size': instance.currentSize,
      'current_source_sha256': instance.currentSourceSha256,
      'published_ver': instance.publishedVer,
      'published_source_sha256': instance.publishedSourceSha256,
      'current_script_profile': instance.currentScriptProfile,
      'published_script_profile': instance.publishedScriptProfile,
      'last_note_at': instance.lastNoteAt?.toIso8601String(),
      'revoked_at': instance.revokedAt?.toIso8601String(),
      'title': instance.title,
      'description': instance.description,
      'slug': instance.slug,
      'superseded_by': instance.supersededBy,
    };

_SeedPlatformDocsResponse _$SeedPlatformDocsResponseFromJson(
  Map<String, dynamic> json,
) => _SeedPlatformDocsResponse(
  seeded: (json['seeded'] as List<dynamic>)
      .map(
        (e) =>
            SeedPlatformDocsResponseSeeded.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
  ok: json['ok'] as bool,
);

Map<String, dynamic> _$SeedPlatformDocsResponseToJson(
  _SeedPlatformDocsResponse instance,
) => <String, dynamic>{'seeded': instance.seeded, 'ok': instance.ok};

_SeedPlatformDocsResponseSeeded _$SeedPlatformDocsResponseSeededFromJson(
  Map<String, dynamic> json,
) => _SeedPlatformDocsResponseSeeded(
  name: json['name'] as String,
  slug: json['slug'] as String,
  action: json['action'] as String,
  detail: json['detail'] as String?,
);

Map<String, dynamic> _$SeedPlatformDocsResponseSeededToJson(
  _SeedPlatformDocsResponseSeeded instance,
) => <String, dynamic>{
  'name': instance.name,
  'slug': instance.slug,
  'action': instance.action,
  'detail': instance.detail,
};

_SetDocumentSlugResponse _$SetDocumentSlugResponseFromJson(
  Map<String, dynamic> json,
) => _SetDocumentSlugResponse(
  publicId: json['public_id'] as String,
  redirected: json['redirected'] as bool,
  slug: json['slug'] as String?,
  retired: json['retired'] as String?,
);

Map<String, dynamic> _$SetDocumentSlugResponseToJson(
  _SetDocumentSlugResponse instance,
) => <String, dynamic>{
  'public_id': instance.publicId,
  'redirected': instance.redirected,
  'slug': instance.slug,
  'retired': instance.retired,
};

_SetDocumentStatusResponse _$SetDocumentStatusResponseFromJson(
  Map<String, dynamic> json,
) => _SetDocumentStatusResponse(
  publicId: json['public_id'] as String,
  status: json['status'] as String,
  supersededBy: json['superseded_by'] as String?,
);

Map<String, dynamic> _$SetDocumentStatusResponseToJson(
  _SetDocumentStatusResponse instance,
) => <String, dynamic>{
  'public_id': instance.publicId,
  'status': instance.status,
  'superseded_by': instance.supersededBy,
};

_SetDocumentTagsResponse _$SetDocumentTagsResponseFromJson(
  Map<String, dynamic> json,
) => _SetDocumentTagsResponse(
  publicId: json['public_id'] as String,
  tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
);

Map<String, dynamic> _$SetDocumentTagsResponseToJson(
  _SetDocumentTagsResponse instance,
) => <String, dynamic>{'public_id': instance.publicId, 'tags': instance.tags};

_SetDocumentVisibilityResponse _$SetDocumentVisibilityResponseFromJson(
  Map<String, dynamic> json,
) => _SetDocumentVisibilityResponse(
  publicId: json['public_id'] as String,
  visibility: json['visibility'] as String,
);

Map<String, dynamic> _$SetDocumentVisibilityResponseToJson(
  _SetDocumentVisibilityResponse instance,
) => <String, dynamic>{
  'public_id': instance.publicId,
  'visibility': instance.visibility,
};

_SetSlugRedirectResponse _$SetSlugRedirectResponseFromJson(
  Map<String, dynamic> json,
) => _SetSlugRedirectResponse(
  slug: json['slug'] as String,
  redirectTo: json['redirect_to'] as String,
  targetSlug: json['target_slug'] as String?,
  targetTitle: json['target_title'] as String?,
);

Map<String, dynamic> _$SetSlugRedirectResponseToJson(
  _SetSlugRedirectResponse instance,
) => <String, dynamic>{
  'slug': instance.slug,
  'redirect_to': instance.redirectTo,
  'target_slug': instance.targetSlug,
  'target_title': instance.targetTitle,
};

_WriteResponse _$WriteResponseFromJson(Map<String, dynamic> json) =>
    _WriteResponse(
      publicId: json['public_id'] as String,
      url: json['url'] as String,
      version: (json['version'] as num).toInt(),
      unchanged: json['unchanged'] as bool,
      sizeBytes: (json['size_bytes'] as num).toInt(),
      sanitizerV: json['sanitizer_v'] as String,
      modified: json['modified'] as bool,
      stripped: (json['stripped'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      willNotRender: (json['will_not_render'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      scriptProfile: json['script_profile'] as String,
      visibility: json['visibility'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      sourceSha256: json['source_sha256'] as String?,
      publishedVersion: (json['published_version'] as num?)?.toInt(),
      title: json['title'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
    );

Map<String, dynamic> _$WriteResponseToJson(_WriteResponse instance) =>
    <String, dynamic>{
      'public_id': instance.publicId,
      'url': instance.url,
      'version': instance.version,
      'unchanged': instance.unchanged,
      'size_bytes': instance.sizeBytes,
      'sanitizer_v': instance.sanitizerV,
      'modified': instance.modified,
      'stripped': instance.stripped,
      'will_not_render': instance.willNotRender,
      'script_profile': instance.scriptProfile,
      'visibility': instance.visibility,
      'tags': instance.tags,
      'source_sha256': instance.sourceSha256,
      'published_version': instance.publishedVersion,
      'title': instance.title,
      'description': instance.description,
      'slug': instance.slug,
    };
