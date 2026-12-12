{# Changed by Gannet Observability. Apache-2.0, see NOTICE. #}
{% test unstructured_data_validation(
    model, column_name, expectation_prompt, llm_model_name=none
) %}
    {{ config(tags=["gannet-tests"]) }}
    {% set prompt_context = "You are a data validator specializing in validating unstructured data." %}
    {{
        return(
            gannet.test_ai_data_validation(
                model, column_name, expectation_prompt, llm_model_name, prompt_context
            )
        )
    }}
{% endtest %}
