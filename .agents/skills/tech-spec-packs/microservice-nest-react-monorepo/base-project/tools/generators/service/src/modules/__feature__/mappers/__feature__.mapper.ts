import type { Create{{FeatureName}}Model, {{FeatureName}}Model } from '../models/{{featureName}}.model';

export function toCreate{{FeatureName}}Model(input: {
  title: string;
  description: string;
}): Create{{FeatureName}}Model {
  return {
    title: input.title,
    description: input.description,
  };
}

export function to{{FeatureName}}Message(model: {{FeatureName}}Model) {
  return {
    id: model.id,
    title: model.title,
    description: model.description,
    createdAt: model.createdAt,
    updatedAt: model.updatedAt,
  };
}
