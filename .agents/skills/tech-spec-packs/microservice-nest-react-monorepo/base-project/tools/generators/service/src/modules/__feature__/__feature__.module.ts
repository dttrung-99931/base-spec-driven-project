import { Module } from '@nestjs/common';
import { {{FeatureName}}Controller } from './{{featureName}}.controller';
import { {{FeatureName}}Repository } from './{{featureName}}.repository';
import { {{FeatureName}}Service } from './{{featureName}}.service';

@Module({
  controllers: [{{FeatureName}}Controller],
  providers: [{{FeatureName}}Service, {{FeatureName}}Repository],
})
export class {{FeatureName}}Module {}
