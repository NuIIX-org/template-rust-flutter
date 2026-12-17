#ifndef PROJECT_CORE_H
#define PROJECT_CORE_H

#ifdef __cplusplus
extern "C" {
#endif

/** Returns static core version string (must NOT be freed). */
const char *project_core_version(void);

/** Evaluates JSON AnalysisRequest; caller must free non-NULL result via project_core_string_free. */
char *project_core_analyze_json(const char *input_json);

/** Releases non-NULL strings returned by project_core_analyze_json. */
void project_core_string_free(char *ptr);

#ifdef __cplusplus
}
#endif

#endif /* PROJECT_CORE_H */
