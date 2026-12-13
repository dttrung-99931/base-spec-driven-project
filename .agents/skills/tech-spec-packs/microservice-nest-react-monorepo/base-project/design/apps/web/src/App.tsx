import { Button, Card, CardContent, CardHeader, CardTitle } from '@packages/ui';

// Gallery shell. Feature screens live under src/features/<feature>/ and are listed here.
export function App() {
  return (
    <main className="mx-auto flex max-w-5xl flex-col gap-6 p-8">
      <header>
        <h1 className="text-2xl font-semibold">Design workspace</h1>
        <p className="text-sm text-muted-foreground">
          Draft screens here with /ui-design before the PRD and SPEC are final. Not part of the app
          build.
        </p>
      </header>

      <Card>
        <CardHeader>
          <CardTitle>Kit check</CardTitle>
        </CardHeader>
        <CardContent className="flex flex-wrap items-center gap-3">
          <Button>Primary</Button>
          <Button variant="secondary">Secondary</Button>
          <Button variant="outline">Outline</Button>
        </CardContent>
      </Card>
    </main>
  );
}
