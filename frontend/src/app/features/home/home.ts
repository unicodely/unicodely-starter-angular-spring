import { httpResource } from '@angular/common/http';
import { Component, computed } from '@angular/core';
import { HlmCardImports } from '@ui/card';

interface Health {
  status: string;
}

/** Start page of the starter. Replace it with the first screen of your app. */
@Component({
  selector: 'app-home',
  imports: [HlmCardImports],
  template: `
    <main class="mx-auto flex min-h-dvh max-w-md flex-col justify-center gap-6 p-6">
      <section hlmCard>
        <div hlmCardHeader>
          <h1 hlmCardTitle>It works</h1>
          <p hlmCardDescription>Angular, Spring Boot and PostgreSQL are running.</p>
        </div>
        <div hlmCardContent>
          <p class="text-sm">
            Backend:
            <strong data-testid="backend-status">{{ status() }}</strong>
          </p>
        </div>
      </section>
      <p class="text-muted-foreground text-center text-sm">
        Next step: <code>/usf:brief</code> in Claude Code.
      </p>
    </main>
  `,
})
export class Home {
  private readonly health = httpResource<Health>(() => '/api/health');

  protected readonly status = computed(() => {
    if (this.health.isLoading()) return 'checking...';
    if (this.health.error()) return 'not reachable';
    return this.health.value()?.status ?? 'unknown';
  });
}
