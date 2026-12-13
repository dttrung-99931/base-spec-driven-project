import {
  cpSync,
  existsSync,
  mkdirSync,
  readFileSync,
  readdirSync,
  renameSync,
  statSync,
  writeFileSync,
} from 'node:fs';
import { join, relative } from 'node:path';

function toPascalCase(value: string): string {
  return value
    .split(/[-_]/)
    .filter(Boolean)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join('');
}

function toCamelCase(value: string): string {
  const pascal = toPascalCase(value);
  return pascal.charAt(0).toLowerCase() + pascal.slice(1);
}

function replaceTokens(content: string, name: string): string {
  const serviceName = name.endsWith('-service') ? name : `${name}-service`;
  const base = serviceName.replace(/-service$/, '');
  const replacements: Record<string, string> = {
    '{{service-name}}': serviceName,
    '{{service_name}}': serviceName.replace(/-/g, '_'),
    '{{ServiceName}}': toPascalCase(base) + 'Service',
    '{{serviceName}}': toCamelCase(base),
    '{{FeatureName}}': toPascalCase(base),
    '{{featureName}}': toCamelCase(base),
    '{{FEATURE_NAME}}': base.replace(/-/g, '_').toUpperCase(),
    '{{packageName}}': `@repo/${serviceName}`,
  };

  let result = content;
  for (const [token, value] of Object.entries(replacements)) {
    result = result.split(token).join(value);
  }
  return result;
}

function walkFiles(dir: string): string[] {
  const entries = readdirSync(dir);
  const files: string[] = [];
  for (const entry of entries) {
    const full = join(dir, entry);
    if (statSync(full).isDirectory()) {
      files.push(...walkFiles(full));
    } else {
      files.push(full);
    }
  }
  return files;
}

function main(): void {
  const input = process.argv[2];
  if (!input) {
    // eslint-disable-next-line no-console
    console.error('Usage: pnpm gen:service <name>');
    process.exit(1);
  }

  const serviceName = input.endsWith('-service') ? input : `${input}-service`;
  const root = join(__dirname, '../..');
  const templateDir = join(__dirname, 'service');
  const targetDir = join(root, 'apps', serviceName);

  if (existsSync(targetDir)) {
    // eslint-disable-next-line no-console
    console.error(`Service already exists: ${targetDir}`);
    process.exit(1);
  }

  mkdirSync(targetDir, { recursive: true });
  cpSync(templateDir, targetDir, { recursive: true });

  const base = serviceName.replace(/-service$/, '');
  const featureName = toCamelCase(base);
  const FeatureName = toPascalCase(base);

  // Rename feature folder and files from placeholders.
  const featureDir = join(targetDir, 'src', 'modules', '__feature__');
  const renamedFeatureDir = join(targetDir, 'src', 'modules', featureName);
  if (existsSync(featureDir)) {
    renameSync(featureDir, renamedFeatureDir);
  }

  for (const file of walkFiles(targetDir)) {
    const relativePath = relative(targetDir, file);
    let nextPath = file;
    if (relativePath.includes('__feature__')) {
      nextPath = join(targetDir, relativePath.replaceAll('__feature__', featureName));
    }
    if (relativePath.includes('__Feature__')) {
      nextPath = join(targetDir, relativePath.replaceAll('__Feature__', FeatureName));
    }
    if (nextPath !== file) {
      mkdirSync(join(nextPath, '..'), { recursive: true });
      renameSync(file, nextPath);
    }
  }

  for (const file of walkFiles(targetDir)) {
    const content = readFileSync(file, 'utf8');
    if (content.includes('{{')) {
      writeFileSync(file, replaceTokens(content, serviceName), 'utf8');
    }
  }

  const envExample = join(targetDir, '.env.example');
  const envFile = join(targetDir, '.env');
  if (existsSync(envExample) && !existsSync(envFile)) {
    writeFileSync(envFile, readFileSync(envExample, 'utf8'), 'utf8');
  }

  const featureUpper = base.replace(/-/g, '_').toUpperCase();
  const schemaFileName = `${serviceName}.ts`;
  const schemaPath = join(root, 'packages', 'config', 'src', 'schemas', schemaFileName);
  if (!existsSync(schemaPath)) {
    const schemaSource = `import { z } from 'zod';
import { baseEnvSchema } from './base';

export const ${toCamelCase(base)}ServiceEnvSchema = baseEnvSchema.extend({
  ${featureUpper}_DATABASE_URL: z.string().url(),
  ${featureUpper}_GRPC_HOST: z.string().min(1).default('0.0.0.0'),
  ${featureUpper}_GRPC_PORT: z.coerce.number().int().positive().default(50051),
  ${featureUpper}_HTTP_PORT: z.coerce.number().int().positive().default(3001),
});

export type ${toPascalCase(base)}ServiceEnv = z.infer<typeof ${toCamelCase(base)}ServiceEnvSchema>;
`;
    writeFileSync(schemaPath, schemaSource, 'utf8');

    const configIndexPath = join(root, 'packages', 'config', 'src', 'index.ts');
    const exportLine = `export { ${toCamelCase(base)}ServiceEnvSchema, type ${toPascalCase(base)}ServiceEnv } from './schemas/${serviceName}';\n`;
    const indexContent = readFileSync(configIndexPath, 'utf8');
    if (!indexContent.includes(`./schemas/${serviceName}`)) {
      writeFileSync(configIndexPath, `${indexContent.trimEnd()}\n${exportLine}`, 'utf8');
    }
  }

  // eslint-disable-next-line no-console
  console.log(
    `Created apps/${serviceName} and packages/config/src/schemas/${schemaFileName}. Next: wire contracts, Prisma, gateway, and tests.`,
  );
}

main();
